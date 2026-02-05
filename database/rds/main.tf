# DB Subnet Group
resource "aws_db_subnet_group" "main" {
  name        = "private-subnet"
  description = "Subnet Group for Database"
  subnet_ids  = var.subnet_ids

  tags = {
    Name = "private-subnet"
  }
}

# DB Parameter Group - Basic
resource "aws_db_parameter_group" "main" {
  name        = "${var.engine}${replace(var.engine_version, ".", "")}"
  description = "${var.engine}${replace(var.engine_version, ".", "")}"
  family      = "${var.engine}${replace(var.engine_version, ".", "")}"

  dynamic "parameter" {
    for_each = var.custom_parameters
    content {
      apply_method = parameter.value.apply_method
      name         = parameter.value.name
      value        = parameter.value.value
    }
  }

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "${var.engine}-${replace(var.engine_version, ".", "")}"
  }
}

# RDS Instance
resource "aws_db_instance" "main" {
  identifier                            = var.identifier
  allocated_storage                     = var.allocated_storage
  storage_type                          = var.storage_type
  engine                                = var.engine
  engine_version                        = var.engine_version
  instance_class                        = var.instance_class
  db_subnet_group_name                  = aws_db_subnet_group.main.name
  parameter_group_name                  = aws_db_parameter_group.main.name
  username                              = var.username
  manage_master_user_password           = true
  port                                  = var.port
  vpc_security_group_ids                = concat(
    [aws_security_group.rds.id], 
    var.allowed_security_group_ids
  )
  multi_az                              = var.multi_az
  storage_encrypted                     = true
  kms_key_id                            = var.kms_key_id
  backup_retention_period               = var.backup_retention_period
  backup_window                         = "19:00-19:30"
  maintenance_window                    = "sat:19:30-sat:20:00"
  skip_final_snapshot                   = var.skip_final_snapshot
  deletion_protection                   = var.deletion_protection
  monitoring_interval                   = var.monitoring_interval
  monitoring_role_arn                   = aws_iam_role.rds_monitoring.arn
  performance_insights_enabled          = var.performance_insights_enabled
  performance_insights_retention_period = var.performance_insights_retention_period
  performance_insights_kms_key_id       = var.kms_key_id
  auto_minor_version_upgrade            = true
  publicly_accessible                   = false

  # gp3 specific settings
  iops                  = var.storage_type == "gp3" ? var.iops : null
  storage_throughput    = var.storage_type == "gp3" ? var.storage_throughput : null
  max_allocated_storage = var.enable_storage_autoscaling ? var.max_allocated_storage : null

  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]
  copy_tags_to_snapshot           = var.copy_tags_to_snapshot

  tags = {
    Name = "${var.project_name}-${var.env}-db"
  }

  lifecycle {
    create_before_destroy = true
    prevent_destroy       = false
  }
}

# Read Replica
resource "aws_db_instance" "read_replica" {
  count = var.create_read_replica ? 1 : 0

  identifier                            = "${var.identifier}-read"
  replicate_source_db                   = aws_db_instance.main.arn
  allocated_storage                     = var.allocated_storage
  storage_type                          = var.storage_type
  instance_class                        = var.read_replica_instance_class
  parameter_group_name                  = aws_db_parameter_group.main.name
  port                                  = var.port
  vpc_security_group_ids                = concat(
    [aws_security_group.rds.id], 
    var.allowed_security_group_ids
  )
  storage_encrypted                     = true
  kms_key_id                            = var.kms_key_id
  skip_final_snapshot                   = true
  deletion_protection                   = false
  monitoring_interval                   = var.monitoring_interval
  monitoring_role_arn                   = aws_iam_role.rds_monitoring.arn
  performance_insights_enabled          = var.performance_insights_enabled
  performance_insights_retention_period = var.performance_insights_retention_period
  performance_insights_kms_key_id       = var.kms_key_id
  auto_minor_version_upgrade            = true
  publicly_accessible                   = false
  backup_retention_period               = 0

  # gp3 specific settings
  iops               = var.storage_type == "gp3" ? var.iops : null
  storage_throughput = var.storage_type == "gp3" ? var.storage_throughput : null

  tags = {
    Name = "${var.project_name}-${var.env}-db-read-replica"
  }
}

# RDS Proxy
resource "aws_db_proxy" "main" {
  count = var.create_rds_proxy ? 1 : 0

  name                   = "${var.project_name}"
  debug_logging          = var.proxy_debug_logging
  engine_family          = var.proxy_engine_family
  idle_client_timeout    = var.proxy_idle_client_timeout
  require_tls            = var.proxy_require_tls
  role_arn               = aws_iam_role.rds_proxy[0].arn
  vpc_security_group_ids = [aws_security_group.rds_proxy[0].id]
  vpc_subnet_ids         = var.subnet_ids

  auth {
    auth_scheme               = "SECRETS"
    client_password_auth_type = var.proxy_client_password_auth_type
    iam_auth                  = var.proxy_iam_auth_enabled ? "REQUIRED" : "DISABLED"
    secret_arn                = aws_secretsmanager_secret.proxy[0].arn
  }

  tags = {
    Name = "${var.project_name}-${var.env}-proxy"
  }
}

resource "aws_db_proxy_default_target_group" "main" {
  count = var.create_rds_proxy ? 1 : 0

  db_proxy_name = aws_db_proxy.main[0].name

  connection_pool_config {
    connection_borrow_timeout    = var.proxy_connection_borrow_timeout
    max_connections_percent      = var.proxy_max_connections_percent
    max_idle_connections_percent = var.proxy_max_idle_connections_percent
    session_pinning_filters      = var.proxy_session_pinning_filters
  }
}

resource "aws_db_proxy_target" "main" {
  count = var.create_rds_proxy ? 1 : 0

  db_proxy_name          = aws_db_proxy.main[0].name
  target_group_name      = aws_db_proxy_default_target_group.main[0].name
  db_instance_identifier = aws_db_instance.main.identifier
}