# RDS Proxy Credentials Secret
# 
# This secret is for APPLICATION USER credentials used by RDS Proxy, NOT the master
# database user. The master user (postgres) credentials are automatically managed
# by AWS via `manage_master_user_password` and stored in a separate secret.
#
# The secret value should be populated outside of Terraform (AWS Console, CLI, or
# a separate secrets management process) with the following structure:
# {
#   "username": "app_user",
#   "password": "your_secure_password_here",
#   "host": "your-db-proxy-endpoint.rds.amazonaws.com",
#   "port": 5432,
#   "dbname": "your_database",
#   "engine": "postgres"
# }

resource "aws_secretsmanager_secret" "proxy" {
  count = var.create_rds_proxy ? 1 : 0

  name                    = "${var.env}/rds-proxy/${var.project_name}"
  description             = "RDS Proxy application user credentials for ${var.project_name} ${var.env}"
  recovery_window_in_days = 30

  tags = {
    Name = "${var.project_name}-${var.env}-rds-proxy-credentials"
  }
}