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

########################################
# KMS Key Configuration
########################################

variable "keys" {
  description = "Map of KMS keys to create"
  type = map(object({
    name                              = optional(string, null)
    description                       = string
    alias_name                        = string
    deletion_window_in_days           = optional(number, 7)
    enable_key_rotation               = optional(bool, false)
    is_enabled                        = optional(bool, true)
    customer_master_key_specification = optional(string, "SYMMETRIC_DEFAULT")
    key_usage                         = optional(string, "ENCRYPT_DECRYPT")
    policy                            = optional(string, null)
    bypass_policy_lock_safety_check   = optional(bool, false)
    multi_region                      = optional(bool, false)
    tags                              = optional(map(string), {})
  }))
  default = {
    main = {
      description = "Main KMS key"
      alias_name  = "alias/main-key"
    }
  }
}

########################################
# Common Configuration
########################################

variable "default_tags" {
  description = "Default tags to apply to all resources"
  type        = map(string)
  default = {
    Terraform = "true"
  }
}
