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
  description = "VPC ID where the EC2 instances will be created"
  type        = string
}

########################################
# EC2 Instance Configuration
########################################

variable "instances" {
  description = "Map of EC2 instances to create"
  type = map(object({
    count                                = optional(number, 1)
    ami                                  = string
    instance_type                        = string
    subnet_id                            = string
    associate_public_ip_address          = optional(bool, false)
    
    # IAM Configuration
    ssm_enabled                          = optional(bool, false) # Use mandatory SSM role
    iam_role_name                        = optional(string, null)  # Reference a role from var.iam_roles
    iam_instance_profile                 = optional(string, null)  # Manual override (existing profile)
    
    vpc_security_group_ids               = optional(list(string), [])
    user_data                            = optional(string, null)
    user_data_replace_on_change          = optional(bool, false)
    monitoring                           = optional(bool, true)
    instance_initiated_shutdown_behavior = optional(string, "stop")
    disable_api_stop                     = optional(bool, false)
    disable_api_termination              = optional(bool, false)
    root_block_device                    = optional(map(any), {})
    ebs_block_devices                    = optional(list(map(any)), [])
    metadata_options                     = optional(map(any), {})
    credit_specification                 = optional(map(any), {})
    enclave_options                      = optional(map(any), {})
    tags                                 = optional(map(string), {})
    ignore_changes                       = optional(list(string), [])
    create_before_destroy                = optional(bool, false)
  }))
  default = {}
}

########################################
# IAM Configuration
########################################

variable "ssm_role_name" {
  description = "Name for the mandatory SSM role"
  type        = string
  default     = null # Will default to project-env-ssm-role if null
}

variable "iam_roles" {
  description = "Map of custom IAM roles to create for this project"
  type = map(object({
    description            = optional(string)
    policy_arns            = optional(list(string), [])
    custom_iam_policies    = optional(map(any), {})
    inline_iam_policies    = optional(map(any), {})
  }))
  default = {}
}



########################################
# Common Configuration
########################################

variable "kms_key_id" {
  description = "KMS key ID for encryption"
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

variable "default_ignore_changes" {
  description = "Default lifecycle ignore_changes for all instances"
  type        = list(string)
  default     = []
}