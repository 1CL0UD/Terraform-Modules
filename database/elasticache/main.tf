########################################
# ElastiCache Subnet Group
########################################

resource "aws_elasticache_subnet_group" "this" {
  name        = "${var.project_name}-${var.env}-subnet-group"
  description = "Subnet group for ${var.project_name} ${var.cache_cluster_type}"
  subnet_ids  = var.subnet_ids

  tags = {
    Name = "${var.project_name}-${var.env}-subnet-group"
  }
}

########################################
# ElastiCache Parameter Group
########################################

resource "aws_elasticache_parameter_group" "this" {
  name        = "${var.project_name}-${var.env}-pg"
  description = "Parameter group for ${var.project_name} ${var.cache_cluster_type}"
  family      = var.parameter_group_family

  dynamic "parameter" {
    for_each = var.custom_parameters
    content {
      name  = parameter.value.name
      value = parameter.value.value
    }
  }

  tags = {
    Name = "${var.project_name}-${var.env}-pg"
  }
}

########################################
# ElastiCache Replication Group (Redis)
########################################

resource "aws_elasticache_replication_group" "this" {
  # Required settings
  replication_group_id = "${var.project_name}-${var.env}-redis"
  description          = "${var.cache_cluster_type} for ${var.project_name}"

  # Engine settings
  engine               = var.engine
  engine_version       = var.engine_version
  node_type            = var.node_type
  port                 = var.port
  parameter_group_name = aws_elasticache_parameter_group.this.name

  # Network
  subnet_group_name  = aws_elasticache_subnet_group.this.name
  security_group_ids = concat(
    [aws_security_group.elasticache.id],
    [for name in var.security_group_names : aws_security_group.this[name].id]
  )

  # Cluster configuration

  # Cluster configuration
  num_cache_clusters         = var.num_cache_clusters
  automatic_failover_enabled = var.automatic_failover_enabled
  multi_az_enabled           = var.multi_az_enabled

  # Encryption
  at_rest_encryption_enabled = var.at_rest_encryption_enabled
  transit_encryption_enabled = var.transit_encryption_enabled
  auth_token                 = var.auth_token

  # Maintenance
  auto_minor_version_upgrade = var.auto_minor_version_upgrade
  maintenance_window         = var.maintenance_window
  snapshot_window            = var.snapshot_window
  snapshot_retention_limit   = var.snapshot_retention_limit

  # Final snapshot
  final_snapshot_identifier = var.final_snapshot_identifier
  skip_final_snapshot       = var.skip_final_snapshot

  # Global Datastore (optional)
  global_replication_group_id = var.global_replication_group_id

  # Notification
  notification_topic_arn = var.notification_topic_arn

  tags = {
    Name = "${var.project_name}-${var.env}-redis"
  }
}

########################################
# ElastiCache Replication Group (Cluster Mode Enabled)
########################################

resource "aws_elasticache_replication_group" "cluster_mode" {
  count = var.cluster_mode_enabled ? 1 : 0

  # Required settings
  replication_group_id = "${var.project_name}-${var.env}-redis-cluster"
  description          = "${var.cache_cluster_type} (Cluster Mode) for ${var.project_name}"

  # Engine settings
  engine               = var.engine
  engine_version       = var.cluster_mode_engine_version
  node_type            = var.node_type
  port                 = var.port
  parameter_group_name = aws_elasticache_parameter_group.this.name

  # Network
  subnet_group_name  = aws_elasticache_subnet_group.this.name
  security_group_ids = concat(
    [aws_security_group.elasticache.id],
    [for name in var.security_group_names : aws_security_group.this[name].id]
  )

  # Cluster configuration

  # Cluster mode settings
  replicas_per_node_group = var.number_cache_clusters
  num_node_groups         = var.redis_shard_count

  # Encryption
  at_rest_encryption_enabled = var.at_rest_encryption_enabled
  transit_encryption_enabled = var.transit_encryption_enabled
  auth_token                 = var.auth_token

  # Maintenance
  auto_minor_version_upgrade = var.auto_minor_version_upgrade
  maintenance_window         = var.maintenance_window
  snapshot_window            = var.snapshot_window
  snapshot_retention_limit   = var.snapshot_retention_limit

  # Final snapshot
  final_snapshot_identifier = var.final_snapshot_identifier
  skip_final_snapshot       = var.skip_final_snapshot

  tags = {
    Name = "${var.project_name}-${var.env}-redis-cluster"
  }
}
