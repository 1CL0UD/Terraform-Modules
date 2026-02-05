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
  description = "VPC ID where the EKS cluster will be created"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for the EKS cluster"
  type        = list(string)
}

########################################
# EKS Cluster Configuration
########################################

variable "cluster_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.34"
}

variable "cluster_endpoint_public_access" {
  description = "Indicates whether the public API server endpoint is enabled"
  type        = bool
  default     = true
}

variable "cluster_endpoint_private_access" {
  description = "Indicates whether the private API server endpoint is enabled"
  type        = bool
  default     = true
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "CIDR blocks allowed to access the public EKS API endpoint"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "cluster_enabled_log_types" {
  description = "List of desired control plane logging types"
  type        = list(string)
  default     = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
}

########################################
# EKS Auto Mode Configuration
########################################

variable "enable_auto_mode" {
  description = "Enable EKS Auto Mode for automatic compute, storage, and load balancing"
  type        = bool
  default     = true
}

variable "auto_mode_node_pools" {
  description = "List of node pools for Auto Mode (empty = AWS decides)"
  type        = list(string)
  default     = []
}

########################################
# Access Entries
########################################

variable "enable_cluster_creator_admin_permissions" {
  description = "Grant cluster creator admin permissions via access entry"
  type        = bool
  default     = true
}

variable "access_entries" {
  description = "Map of access entries to create for the cluster"
  type = map(object({
    principal_arn = string
    type          = optional(string, "STANDARD")
    policy_associations = optional(map(object({
      policy_arn = string
      access_scope = object({
        type       = string
        namespaces = optional(list(string))
      })
    })), {})
  }))
  default = {}
}

########################################
# Pod Identity Configuration
########################################

variable "pod_identity_associations" {
  description = "Map of pod identity associations to create"
  type = map(object({
    namespace        = string
    service_account  = string
    role_arn         = optional(string)
    create_role      = optional(bool, false)
    role_policy_arns = optional(list(string), [])
    role_policy = optional(list(object({
      sid       = string
      effect    = string
      actions   = list(string)
      resources = list(string)
    })), [])
  }))
  default = {}
}

########################################
# Security Groups
########################################

variable "cluster_security_group_additional_rules" {
  description = "Additional security group rules for the cluster"
  type = map(object({
    description              = optional(string)
    protocol                 = string
    from_port                = number
    to_port                  = number
    type                     = string
    cidr_blocks              = optional(list(string))
    ipv6_cidr_blocks         = optional(list(string))
    source_security_group_id = optional(string)
    self                     = optional(bool)
  }))
  default = {}
}

variable "custom_security_groups" {
  description = "Map of custom security groups to create alongside the cluster"
  type = map(object({
    name        = optional(string)
    description = optional(string, "Custom EKS Security Group")
    ingress_rules = optional(list(object({
      description     = optional(string)
      from_port       = number
      to_port         = number
      protocol        = string
      cidr_blocks     = optional(list(string))
      security_groups = optional(list(string))
      self            = optional(bool, false)
    })), [])
    egress_rules = optional(list(object({
      description = optional(string)
      from_port   = number
      to_port     = number
      protocol    = string
      cidr_blocks = optional(list(string), ["0.0.0.0/0"])
    })), [{ from_port = 0, to_port = 0, protocol = "-1", cidr_blocks = ["0.0.0.0/0"] }])
  }))
  default = {}
}

########################################
# Tags
########################################

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
