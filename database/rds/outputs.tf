# # RDS Module Outputs

# output "db_instance_id" {
#   description = "The RDS instance identifier"
#   value       = aws_db_instance.main.id
# }

# output "db_instance_endpoint" {
#   description = "The RDS instance endpoint"
#   value       = aws_db_instance.main.endpoint
# }

# output "db_instance_arn" {
#   description = "The RDS instance ARN"
#   value       = aws_db_instance.main.arn
# }

# output "db_instance_port" {
#   description = "The RDS instance port"
#   value       = aws_db_instance.main.port
# }

# output "db_instance_address" {
#   description = "The RDS instance address"
#   value       = aws_db_instance.main.address
# }

# output "db_instance_username" {
#   description = "The RDS instance master username"
#   value       = aws_db_instance.main.username
#   sensitive   = true
# }

# output "db_instance_master_user_secret_arn" {
#   description = "The ARN of the AWS-managed master user secret in Secrets Manager"
#   value       = aws_db_instance.main.master_user_secret[0].secret_arn
# }

# output "db_subnet_group_name" {
#   description = "The DB subnet group name"
#   value       = aws_db_subnet_group.main.name
# }

# output "db_subnet_group_arn" {
#   description = "The DB subnet group ARN"
#   value       = aws_db_subnet_group.main.arn
# }

# output "db_parameter_group_name" {
#   description = "The DB parameter group name"
#   value       = aws_db_parameter_group.main.name
# }

# output "db_parameter_group_arn" {
#   description = "The DB parameter group ARN"
#   value       = aws_db_parameter_group.main.arn
# }

# output "db_security_group_id" {
#   description = "The RDS security group ID"
#   value       = aws_security_group.rds.id
# }

# # Read Replica Outputs
# output "read_replica_id" {
#   description = "The read replica identifier (if created)"
#   value       = var.create_read_replica ? aws_db_instance.read_replica[0].id : null
# }

# output "read_replica_endpoint" {
#   description = "The read replica endpoint (if created)"
#   value       = var.create_read_replica ? aws_db_instance.read_replica[0].endpoint : null
# }

# output "read_replica_arn" {
#   description = "The read replica ARN (if created)"
#   value       = var.create_read_replica ? aws_db_instance.read_replica[0].arn : null
# }

# # RDS Proxy Outputs
# output "rds_proxy_id" {
#   description = "The RDS proxy identifier (if created)"
#   value       = var.create_rds_proxy ? aws_db_proxy.main[0].id : null
# }

# output "rds_proxy_endpoint" {
#   description = "The RDS proxy endpoint (if created)"
#   value       = var.create_rds_proxy ? aws_db_proxy.main[0].endpoint : null
# }

# output "rds_proxy_arn" {
#   description = "The RDS proxy ARN (if created)"
#   value       = var.create_rds_proxy ? aws_db_proxy.main[0].arn : null
# }

# output "rds_proxy_security_group_id" {
#   description = "The RDS proxy security group ID (if created)"
#   value       = var.create_rds_proxy ? aws_security_group.rds_proxy[0].id : null
# }

# # RDS Proxy Credentials Secret Output
# output "rds_proxy_credentials_secret_arn" {
#   description = "The RDS Proxy credentials secret ARN (if proxy created)"
#   value       = var.create_rds_proxy ? aws_secretsmanager_secret.proxy[0].arn : null
# }

# output "rds_proxy_credentials_secret_name" {
#   description = "The RDS Proxy credentials secret name (if proxy created)"
#   value       = var.create_rds_proxy ? aws_secretsmanager_secret.proxy[0].name : null
# }

# # IAM Role Outputs
# output "rds_monitoring_role_arn" {
#   description = "The RDS monitoring role ARN"
#   value       = aws_iam_role.rds_monitoring.arn
# }

# output "rds_monitoring_role_name" {
#   description = "The RDS monitoring role name"
#   value       = aws_iam_role.rds_monitoring.name
# }

# output "rds_proxy_role_arn" {
#   description = "The RDS proxy role ARN (if created)"
#   value       = var.create_rds_proxy ? aws_iam_role.rds_proxy[0].arn : null
# }

# output "rds_proxy_role_name" {
#   description = "The RDS proxy role name (if created)"
#   value       = var.create_rds_proxy ? aws_iam_role.rds_proxy[0].name : null
# }