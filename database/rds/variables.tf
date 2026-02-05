# Required Variables

variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "env" {
  description = "Environment name (e.g., production, staging)"
  type        = string
}

variable "account_id" {
  description = "AWS Account ID"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where RDS will be deployed"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block for security group ingress"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for the RDS subnet group"
  type        = list(string)
}

variable "kms_key_id" {
  description = "KMS Key ID for RDS encryption"
  type        = string
}

# Optional Variables with Defaults

variable "identifier" {
  description = "Database identifier"
  type        = string
  default     = null
}

variable "engine" {
  description = "Database engine (postgres, mysql, aurora-postgresql, aurora-mysql)"
  type        = string
  default     = "postgres"
}

variable "engine_version" {
  description = "Database engine version"
  type        = string
  default     = "16.9"
}

variable "instance_class" {
  description = "Database instance class"
  type        = string
  default     = "db.t4g.xlarge"
}

variable "allocated_storage" {
  description = "Initial allocated storage in GB"
  type        = number
  default     = 100
}

variable "max_allocated_storage" {
  description = "Maximum allocated storage for auto-scaling in GB"
  type        = number
  default     = 1000
}

variable "enable_storage_autoscaling" {
  description = "Enable storage auto-scaling"
  type        = bool
  default     = true
}

variable "storage_type" {
  description = "Storage type (gp2, gp3, io1, io2)"
  type        = string
  default     = "gp3"
}

variable "iops" {
  description = "IOPS for gp3/io1/io2 storage"
  type        = number
  default     = 3000
}

variable "storage_throughput" {
  description = "Storage throughput for gp3 in MB/s"
  type        = number
  default     = 125
}

variable "username" {
  description = "Database master username"
  type        = string
  default     = "postgres"
}

variable "port" {
  description = "Database port"
  type        = number
  default     = 5432
}

variable "multi_az" {
  description = "Enable Multi-AZ deployment"
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Backup retention period in days (0-35)"
  type        = number
  default     = 7
}

variable "monitoring_interval" {
  description = "Enhanced monitoring interval in seconds (0, 1, 5, 10, 15, 30, 60)"
  type        = number
  default     = 60
}

variable "performance_insights_enabled" {
  description = "Enable Performance Insights"
  type        = bool
  default     = true
}

variable "performance_insights_retention_period" {
  description = "Performance Insights retention period in days (7, 731)"
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot on deletion"
  type        = bool
  default     = false
}

# Read Replica Configuration

variable "create_read_replica" {
  description = "Create a read replica"
  type        = bool
  default     = false
}

variable "read_replica_instance_class" {
  description = "Read replica instance class"
  type        = string
  default     = "db.t4g.medium"
}

# RDS Proxy Configuration

variable "create_rds_proxy" {
  description = "Create RDS Proxy"
  type        = bool
  default     = true
}

variable "proxy_engine_family" {
  description = "RDS Proxy engine family (POSTGRESQL, MYSQL)"
  type        = string
  default     = "POSTGRESQL"
}

variable "proxy_debug_logging" {
  description = "Enable RDS Proxy debug logging"
  type        = bool
  default     = false
}

variable "proxy_idle_client_timeout" {
  description = "RDS Proxy idle client timeout in seconds"
  type        = number
  default     = 1800
}

variable "proxy_require_tls" {
  description = "Require TLS for RDS Proxy connections"
  type        = bool
  default     = false
}

variable "proxy_client_password_auth_type" {
  description = "Client password auth type (POSTGRES_SCRAM_SHA_256, MYSQL_NATIVE_PASSWORD)"
  type        = string
  default     = "POSTGRES_SCRAM_SHA_256"
}

variable "proxy_iam_auth_enabled" {
  description = "Enable IAM authentication for RDS Proxy"
  type        = bool
  default     = false
}

variable "proxy_connection_borrow_timeout" {
  description = "RDS Proxy connection borrow timeout in seconds"
  type        = number
  default     = 120
}

variable "proxy_max_connections_percent" {
  description = "RDS Proxy max connections percent"
  type        = number
  default     = 100
}

variable "proxy_max_idle_connections_percent" {
  description = "RDS Proxy max idle connections percent"
  type        = number
  default     = 50
}

variable "proxy_session_pinning_filters" {
  description = "RDS Proxy session pinning filters"
  type        = list(string)
  default     = []
}

# Security Group Configuration

variable "allowed_cidr_blocks" {
  description = "List of CIDR blocks allowed to access RDS"
  type        = list(string)
  default     = []
}

variable "allowed_security_group_ids" {
  description = "List of security group IDs allowed to access RDS (via proxy if enabled)"
  type        = list(string)
  default     = []
}

variable "allowed_direct_security_group_ids" {
  description = "List of security group IDs allowed to access RDS directly (bypassing proxy)"
  type        = list(string)
  default     = []
}

variable "copy_tags_to_snapshot" {
  description = "Copy tags to snapshot"
  type        = bool
  default     = true
}

# Custom Parameter Group Configuration

variable "custom_parameters" {
  description = "Custom parameter group parameters"
  type = list(object({
    name         = string
    value        = string
    apply_method = string
  }))
  default = []
}