# RDS Security Group
resource "aws_security_group" "rds" {
  name        = "rds-sg"
  description = "RDS Postgres SG"
  vpc_id      = var.vpc_id

  revoke_rules_on_delete = false

  tags = {
    Name = "rds-sg"
  }
}

# Egress rule - allow all outbound traffic
resource "aws_security_group_rule" "rds_egress" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.rds.id
}

# Ingress rules from VPC CIDR
resource "aws_security_group_rule" "rds_ingress_vpc_cidr" {
  count = length(var.allowed_cidr_blocks) > 0 ? 1 : 0

  type              = "ingress"
  from_port         = var.port
  to_port           = var.port
  protocol          = "tcp"
  cidr_blocks       = var.allowed_cidr_blocks
  security_group_id = aws_security_group.rds.id
  description       = "Allow access from VPC CIDR"
}

# Ingress rules from security groups (direct access, bypasses proxy)
resource "aws_security_group_rule" "rds_ingress_sg" {
  count = length(var.allowed_direct_security_group_ids)

  type                     = "ingress"
  from_port                = var.port
  to_port                  = var.port
  protocol                 = "tcp"
  source_security_group_id = var.allowed_direct_security_group_ids[count.index]
  security_group_id        = aws_security_group.rds.id
  description              = "Direct access from SG ${var.allowed_direct_security_group_ids[count.index]}"
}

# Ingress rule from RDS Proxy (if proxy is enabled)
resource "aws_security_group_rule" "rds_ingress_proxy" {
  count = var.create_rds_proxy ? 1 : 0

  type                     = "ingress"
  from_port                = var.port
  to_port                  = var.port
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.rds_proxy[0].id
  security_group_id        = aws_security_group.rds.id
  description              = "Allow access from RDS Proxy"
}

# RDS Proxy Security Group
resource "aws_security_group" "rds_proxy" {
  count = var.create_rds_proxy ? 1 : 0

  name        = "rds-proxy-sg"
  description = "RDS Proxy SG"
  vpc_id      = var.vpc_id

  revoke_rules_on_delete = false

  tags = {
    Name = "rds-proxy-sg"
  }
}

# RDS Proxy Egress rule - allow all outbound traffic
resource "aws_security_group_rule" "rds_proxy_egress" {
  count = var.create_rds_proxy ? 1 : 0

  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.rds_proxy[0].id
}

# RDS Proxy Ingress rules from VPC CIDR
resource "aws_security_group_rule" "rds_proxy_ingress_vpc_cidr" {
  count = var.create_rds_proxy && length(var.allowed_cidr_blocks) > 0 ? 1 : 0

  type              = "ingress"
  from_port         = var.port
  to_port           = var.port
  protocol          = "tcp"
  cidr_blocks       = var.allowed_cidr_blocks
  security_group_id = aws_security_group.rds_proxy[0].id
  description       = "Allow access from VPC CIDR"
}

# RDS Proxy Ingress rules from security groups
resource "aws_security_group_rule" "rds_proxy_ingress_sg" {
  count = var.create_rds_proxy ? length(var.allowed_security_group_ids) : 0

  type                     = "ingress"
  from_port                = var.port
  to_port                  = var.port
  protocol                 = "tcp"
  source_security_group_id = var.allowed_security_group_ids[count.index]
  security_group_id        = aws_security_group.rds_proxy[0].id
  description              = "Allow access from SG ${var.allowed_security_group_ids[count.index]}"
}

# RDS Proxy Ingress rule to RDS instance
resource "aws_security_group_rule" "rds_proxy_egress_to_rds" {
  count = var.create_rds_proxy ? 1 : 0

  type                     = "ingress"
  from_port                = var.port
  to_port                  = var.port
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.rds.id
  security_group_id        = aws_security_group.rds_proxy[0].id
  description              = "Allow Proxy to access RDS instance"
}
