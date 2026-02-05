# RDS Monitoring Role
resource "aws_iam_role" "rds_monitoring" {
  name = "${var.project_name}-${var.env}-rds-monitoring-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "monitoring.rds.amazonaws.com"
      }
    }]
  })

  tags = {
    Name = "${var.project_name}-${var.env}-rds-monitoring-role"
  }
}

# RDS Monitoring Role Policy Attachment
resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  role       = aws_iam_role.rds_monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

# RDS Proxy Role
resource "aws_iam_role" "rds_proxy" {
  count = var.create_rds_proxy ? 1 : 0

  name = "${var.project_name}-${var.env}-rds-proxy-role"
  path = "/service-role/"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "rds.amazonaws.com"
      }
    }]
  })

  description = "Allows RDS Proxy access to database connection credentials"

  tags = {
    Name = "${var.project_name}-${var.env}-rds-proxy-role"
  }
}

# RDS Proxy Policy
resource "aws_iam_policy" "rds_proxy_secrets" {
  count = var.create_rds_proxy ? 1 : 0

  name        = "${var.project_name}rds-proxy-policy"
  path        = "/service-role/"
  description = "Allows RDS Proxy to access database credentials"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "GetSecretValue"
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue"
        ]
        Resource = aws_secretsmanager_secret.proxy[0].arn
      },
      {
        Sid    = "DecryptSecretValue"
        Effect = "Allow"
        Action = [
          "kms:Decrypt"
        ]
        Resource = [
          var.kms_key_id
        ]
        Condition = {
          StringEquals = {
            "kms:ViaService" = "secretsmanager.${data.aws_region.current.id}.amazonaws.com"
          }
        }
      }
    ]
  })

  tags = {}
}

# RDS Proxy Policy Attachment
resource "aws_iam_role_policy_attachment" "rds_proxy_secrets" {
  count = var.create_rds_proxy ? 1 : 0

  role       = aws_iam_role.rds_proxy[0].name
  policy_arn = aws_iam_policy.rds_proxy_secrets[0].arn
}

# Data source for current region
data "aws_region" "current" {}