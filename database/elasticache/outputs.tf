########################################
# ElastiCache Outputs
########################################

output "replication_group_id" {
  description = "Replication group ID"
  value       = aws_elasticache_replication_group.this.id
}

output "replication_group_arn" {
  description = "Replication group ARN"
  value       = aws_elasticache_replication_group.this.arn
}

output "primary_endpoint_address" {
  description = "Primary endpoint address"
  value       = aws_elasticache_replication_group.this.primary_endpoint_address
}

output "primary_endpoint_port" {
  description = "Primary endpoint port"
  value       = aws_elasticache_replication_group.this.primary_endpoint_port
}

output "reader_endpoint_address" {
  description = "Reader endpoint address"
  value       = aws_elasticache_replication_group.this.reader_endpoint_address
}

output "reader_endpoint_port" {
  description = "Reader endpoint port"
  value       = aws_elasticache_replication_group.this.reader_endpoint_port
}

output "configuration_endpoint_address" {
  description = "Configuration endpoint address (for cluster mode)"
  value       = try(aws_elasticache_replication_group.this.configuration_endpoint_address, null)
}

output "cluster_mode_enabled" {
  description = "Whether cluster mode is enabled"
  value       = var.cluster_mode_enabled
}

########################################
# Cluster Mode Outputs
########################################

output "cluster_mode_replication_group_id" {
  description = "Cluster mode replication group ID"
  value       = try(aws_elasticache_replication_group.cluster_mode[0].id, null)
}

output "cluster_mode_configuration_endpoint_address" {
  description = "Cluster mode configuration endpoint address"
  value       = try(aws_elasticache_replication_group.cluster_mode[0].configuration_endpoint_address, null)
}

########################################
# Security Group Outputs
########################################

output "security_group_id" {
  description = "ElastiCache security group ID"
  value       = aws_security_group.elasticache.id
}

output "security_group_arn" {
  description = "ElastiCache security group ARN"
  value       = aws_security_group.elasticache.arn
}

########################################
# Other Outputs
########################################

output "subnet_group_name" {
  description = "ElastiCache subnet group name"
  value       = aws_elasticache_subnet_group.this.name
}

output "parameter_group_name" {
  description = "ElastiCache parameter group name"
  value       = aws_elasticache_parameter_group.this.name
}

output "engine" {
  description = "Cache engine"
  value       = var.engine
}

output "engine_version" {
  description = "Engine version"
  value       = var.engine_version
}

output "node_type" {
  description = "Node type"
  value       = var.node_type
}

output "port" {
  description = "Port number"
  value       = var.port
}
