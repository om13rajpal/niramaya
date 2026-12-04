# Generated here and read by the host at boot. They live in Terraform state, so keep state local and out of git.
resource "random_password" "generated" {
  for_each = toset(["jwt_secret", "field_key", "bot_api_key", "telegram_webhook_secret"])
  length   = 40
  special  = false
}

resource "aws_ssm_parameter" "generated" {
  for_each = random_password.generated
  name     = "${local.param_path}/${upper(each.key)}"
  type     = "SecureString"
  value    = each.value.result
}

# Set the real values by hand: aws ssm put-parameter --overwrite ...
# A value of "unset" is skipped when the host writes its .env, so the app falls back to its offline path.
resource "aws_ssm_parameter" "manual" {
  for_each = toset([
    "DATABASE_URL", "NEO4J_URI", "NEO4J_USER", "NEO4J_PASSWORD",
    "S3_ENDPOINT_URL", "S3_BUCKET", "AWS_ACCESS_KEY_ID", "AWS_SECRET_ACCESS_KEY",
    "SARVAM_API_KEY", "GEMINI_API_KEY",
    "TELEGRAM_BOT_TOKEN", "RESEND_API_KEY", "MAIL_FROM", "MAIL_ONLY_TO",
  ])
  name  = "${local.param_path}/${each.key}"
  type  = "SecureString"
  value = "unset"
  lifecycle {
    ignore_changes = [value]
  }
}
