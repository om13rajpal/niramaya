#!/usr/bin/env bash
# Usage on the host: sudo /opt/niramaya/deploy.sh [api] [web] [admin] [bot]
# Pulls the latest images from ECR and (re)starts the services you name.
set -euo pipefail
cd /opt/niramaya
source ./env.sh

aws ecr get-login-password --region "$AWS_REGION" |
  docker login --username AWS --password-stdin "$REGISTRY"

# Rebuild .env from SSM so a changed parameter takes effect on the next deploy.
./render-env.sh

profiles=()
for svc in "$@"; do profiles+=(--profile "$svc"); done

docker compose "${profiles[@]}" pull --ignore-pull-failures
docker compose "${profiles[@]}" up -d --remove-orphans
docker image prune -f
