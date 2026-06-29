# ─────────────────────────────
# CREATE SECRET
# ─────────────────────────────
resource "aws_secretsmanager_secret" "this" {
  name                    = "${var.name_tag}-secrets"
  description             = var.secret_description
  recovery_window_in_days = 0

  tags = {
    Name        = "${var.name_tag}-secrets"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}