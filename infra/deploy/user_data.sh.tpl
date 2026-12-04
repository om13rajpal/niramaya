#!/usr/bin/env bash
set -euxo pipefail
exec > >(tee /var/log/niramaya-boot.log) 2>&1

dnf install -y docker jq cronie
systemctl enable --now docker crond
mkdir -p /usr/libexec/docker/cli-plugins
arch=$(uname -m)
curl -fsSL "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-$arch" \
  -o /usr/libexec/docker/cli-plugins/docker-compose
chmod +x /usr/libexec/docker/cli-plugins/docker-compose

# 1 GB of RAM is tight for five containers, so add swap.
if [ ! -f /swapfile ]; then
  fallocate -l 2G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi
echo 'vm.swappiness=60' > /etc/sysctl.d/99-niramaya.conf && sysctl --system

mkdir -p /opt/niramaya
cd /opt/niramaya

cat > docker-compose.yml <<'COMPOSE_EOF'
${compose_yml}
COMPOSE_EOF

cat > Caddyfile <<'CADDY_EOF'
${caddyfile}
CADDY_EOF

cat > deploy.sh <<'DEPLOY_EOF'
${deploy_sh}
DEPLOY_EOF
chmod +x deploy.sh

cat > env.sh <<ENVSH_EOF
export AWS_REGION=${region}
export REGISTRY=${registry}
ENVSH_EOF

# .env comes from SSM Parameter Store. A value of "unset" is left out so the app uses its offline path.
cat > render-env.sh <<'RENDER_EOF'
#!/usr/bin/env bash
set -euo pipefail
cd /opt/niramaya
source ./env.sh
tmp=$(mktemp)
aws ssm get-parameters-by-path --region "$AWS_REGION" --path ${param_path} --with-decryption \
  --query 'Parameters[].[Name,Value]' --output text |
  while IFS=$'\t' read -r name value; do
    [ "$value" = "unset" ] && continue
    echo "$(basename "$name")=$value"
  done > "$tmp"
cat >> "$tmp" <<ENV_EOF
ENV=production
WEB_DOMAIN=${web_domain}
ADMIN_DOMAIN=${admin_domain}
ACME_EMAIL=${acme_email}
REGISTRY=$REGISTRY
AWS_REGION=$AWS_REGION
PUBLIC_URL=https://${web_domain}
ENV_EOF
chmod 600 "$tmp"
mv "$tmp" .env
RENDER_EOF
chmod +x render-env.sh
./render-env.sh

# Supabase (free) pauses after 7 days idle and Aura Free after 3: the readiness check touches both, so poll it.
echo '0 */6 * * * root curl -fsS -m 20 https://${web_domain}/api/health/ready >/dev/null 2>&1 || true' > /etc/cron.d/niramaya-keepalive

# Caddy starts now. api, web, admin and bot start once images are pushed:
#   sudo /opt/niramaya/deploy.sh api web admin bot
docker compose up -d caddy
