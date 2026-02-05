########################################
# Required Variables
########################################

variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "env" {
  description = "Environment name (e.g., production, staging, dev)"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where ElastiCache will be deployed"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for the ElastiCache subnet group"
  type        = list(string)
}

########################################
# Engine Configuration
########################################

variable "engine" {
  description = "Cache engine (redis or memcached)"
  type        = string
  default     = "redis"
}

variable "engine_version" {
  description = "Engine version"
  type        = string
  default     = "7.1"
}

variable "cache_cluster_type" {
  description = "Description of the cache cluster type"
  type        = string
  default     = "Redis"
}

variable "node_type" {
  description = "ElastiCache node type"
  type        = string
  default     = "cache.t3.small"
}

variable "port" {
  description = "Port number"
  type        = number
  default     = 6379
}

variable "parameter_group_family" {
  description = "Parameter group family"
  type        = string
  default     = "redis7"
}

variable "custom_parameters" {
  description = "Custom parameters for the parameter group"
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

########################################
# Cluster Configuration
########################################

variable "num_cache_clusters" {
  description = "Number of cache clusters (1 for standalone, 2+ for replication)"
  type        = number
  default     = 1
}

variable "automatic_failover_enabled" {
  description = "Enable automatic failover"
  type        = bool
  default     = false
}

variable "multi_az_enabled" {
  description = "Enable Multi-AZ"
  type        = bool
  default     = false
}

variable "cluster_mode_enabled" {
  description = "Enable cluster mode"
  type        = bool
  default     = false
}

variable "number_cache_clusters" {
  description = "Number of cache clusters for cluster mode"
  type        = number
  default     = 1
}

variable "redis_shard_count" {
  description = "Number of shards for cluster mode"
  type        = number
  default     = 1
}

variable "cluster_mode_engine_version" {
  description = "Engine version for cluster mode"
  type        = string
  default     = "7.1"
}

########################################
# Encryption
########################################

variable "at_rest_encryption_enabled" {
  description = "Enable encryption at rest"
  type        = bool
  default     = false
}

variable "transit_encryption_enabled" {
  description = "Enable encryption in transit"
  type        = bool
  default     = false
}

variable "auth_token" {
  description = "Auth token for Redis (required if transit_encryption_enabled is true)"
  type        = string
  default     = null
  sensitive   = true
}

########################################
# Security Group Configuration
########################################

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to access ElastiCache"
  type        = list(string)
  default     = []
}

variable "allowed_security_group_ids" {
  description = "Security group IDs allowed to access ElastiCache"
  type        = list(string)
  default     = []
}

variable "security_groups" {
  description = "Map of additional security groups to create"
  type = map(object({
    name               = optional(string, null)
    description        = optional(string, "")
    egress_cidr_blocks = optional(list(string), ["0.0.0.0/0"])
    egress_from_port   = optional(number, 0)
    egress_to_port     = optional(number, 0)
    egress_protocol    = optional(string, "-1")
    ingress_rules = optional(list(object({
      description      = optional(string, null)
      from_port        = number
      to_port          = number
      protocol         = string
      cidr_blocks      = optional(list(string), null)
      ipv6_cidr_blocks = optional(list(string), null)
      prefix_list_ids  = optional(list(string), null)
      security_groups  = optional(list(string), null)
      self             = optional(bool, false)
    })), [])
    tags = optional(map(string), {})
  }))
  default = {}
}

variable "security_group_names" {
  description = "List of names of internally created security groups to attach to the ElastiCache cluster"
  type        = list(string)
  default     = []
}

########################################
# Maintenance Configuration
########################################

variable "auto_minor_version_upgrade" {
  description = "Enable automatic minor version upgrades"
  type        = bool
  default     = true
}

variable "maintenance_window" {
  description = "Maintenance window (e.g., 'thu:03:00-thu:04:00')"
  type        = string
  default     = "thu:03:00-thu:04:00"
}

variable "snapshot_window" {
  description = "Snapshot time window"
  type        = string
  default     = "03:00-05:00"
}

variable "snapshot_retention_limit" {
  description = "Snapshot retention limit in days (0-35)"
  type        = number
  default     = 7
}

variable "final_snapshot_identifier" {
  description = "Final snapshot identifier"
  type        = string
  default     = null
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot on deletion"
  type        = bool
  default     = false
}

########################################
# Advanced Configuration
########################################

variable "global_replication_group_id" {
  description = "Global replication group ID"
  type        = string
  default     = null
}

variable "notification_topic_arn" {
  description = "SNS topic ARN for notifications"
  type        = string
  default     = null
}
