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
  description = "VPC ID where EFS will be created"
  type        = string
}

variable "region" {
  description = "AWS Region"
  type        = string
}

########################################
# EFS File System Configuration
########################################

variable "file_systems" {
  description = "Map of EFS file systems to create"
  type = map(object({
    name                            = optional(string, null)
    encrypted                       = optional(bool, true)
    kms_key_id                      = optional(string, null)
    performance_mode                = optional(string, "generalPurpose")
    throughput_mode                 = optional(string, "elastic")
    provisioned_throughput_in_mibps = optional(number, 0)
    lifecycle_policies = optional(list(object({
      transition_to_ia                    = optional(string, null)
      transition_to_primary_storage_class = optional(string, null)
      transition_to_archive               = optional(string, null)
    })), [])
    protection = optional(object({
      replication_overwrite = optional(string, "ENABLED")
    }), {})
    allowed_cidr_blocks = optional(list(string), [])
    tags                = optional(map(string), {})
  }))
  default = {
    main = {}
  }
}

########################################
# EFS Mount Target Configuration
########################################

variable "mount_targets" {
  description = "Map of EFS mount targets to create"
  type = map(object({
    file_system_key    = string
    subnet_id          = string
    ip_address         = optional(string, null)
    ip_address_type    = optional(string, "IPV4_ONLY")
    security_group_ids = optional(list(string), null)
  }))
  default = {}
}

########################################
# EFS Access Point Configuration
########################################

variable "access_points" {
  description = "Map of EFS access points to create"
  type = map(object({
    file_system_key = string
    name            = optional(string, null)
    posix_user = optional(object({
      uid            = optional(number, null)
      gid            = optional(number, null)
      secondary_gids = optional(list(number), [])
    }), null)
    root_directory = optional(object({
      path = optional(string, "/")
      creation_info = optional(object({
        owner_uid   = optional(number, null)
        owner_gid   = optional(number, null)
        permissions = optional(string, null)
      }), null)
    }), null)
    tags = optional(map(string), {})
  }))
  default = {}
}

########################################
# Common Configuration
########################################

variable "default_kms_key_id" {
  description = "Default KMS key ID for EFS encryption"
  type        = string
  default     = null
}

variable "default_tags" {
  description = "Default tags to apply to all resources"
  type        = map(string)
  default = {
    Terraform = "true"
  }
}
