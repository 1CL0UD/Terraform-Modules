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

variable "authentication_mode" {
  description = "Authentication mode for the EKS cluster (API or API_AND_CONFIG_MAP)"
  type        = string
  default     = "API"
}

variable "endpoint_private_access" {
  description = "Indicates whether the private API server endpoint is enabled"
  type        = bool
  default     = true
}

variable "endpoint_public_access" {
  description = "Indicates whether the public API server endpoint is enabled"
  type        = bool
  default     = true
}

variable "public_access_cidrs" {
  description = "CIDR blocks allowed to access the public EKS API endpoint"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "service_ipv4_cidr" {
  description = "The CIDR block to assign Kubernetes service IP addresses from"
  type        = string
  default     = "172.20.0.0/16"
}

variable "cluster_log_types" {
  description = "List of desired control plane logging types"
  type        = list(string)
  default     = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
}

variable "zonal_shift_enabled" {
  description = "Whether zonal shift is enabled"
  type        = bool
  default     = true
}

variable "cluster_security_group_ids" {
  description = "List of additional security group IDs to attach to the EKS cluster"
  type        = list(string)
  default     = null
}

########################################
# EKS Cluster Security Group Configuration
########################################

variable "cluster_inbound_cidr_blocks" {
  description = "CIDR blocks allowed for inbound traffic to EKS cluster"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

########################################
# IAM Role Configuration
########################################

variable "cluster_role_name" {
  description = "Name for the EKS cluster IAM role"
  type        = string
  default     = "AmazonEKSAutoClusterRole"
}

variable "node_role_name" {
  description = "Name for the EKS node IAM role"
  type        = string
  default     = "AmazonEKSAutoNodeRole"
}

########################################
# EKS Access Entries
########################################

variable "admin_arn" {
  description = "ARN of the admin IAM principal for EKS access entry"
  type        = string
  default     = null
}

variable "create_admin_access_entry" {
  description = "Whether to create admin access entry"
  type        = bool
  default     = false
}

variable "gitlab_arn" {
  description = "ARN of the GitLab IAM principal for EKS access entry"
  type        = string
  default     = null
}

########################################
# OIDC Provider
########################################

variable "create_oidc_provider" {
  description = "Whether to create IAM OpenID Connect provider"
  type        = bool
  default     = true
}

########################################
# EKS Pod Identity (Optional)
########################################

variable "pod_identity_enabled" {
  description = "Whether to enable EKS Pod Identity"
  type        = bool
  default     = false
}

variable "pod_identity_namespace" {
  description = "Kubernetes namespace for EKS Pod Identity"
  type        = string
  default     = "default"
}

variable "pod_identity_service_account" {
  description = "Kubernetes service account for EKS Pod Identity"
  type        = string
  default     = ""
}

variable "pod_identity_policy" {
  description = "IAM policy statements for EKS Pod Identity role"
  type = list(object({
    sid       = string
    effect    = string
    actions   = list(string)
    resources = list(string)
  }))
  default = null
}

########################################
# Custom Security Groups
########################################

variable "custom_security_groups" {
  description = "List of custom security groups to create"
  type = list(object({
    name        = string
    description = optional(string)
    ingress = optional(list(object({
      cidr_blocks      = optional(list(string))
      from_port        = optional(number)
      to_port          = optional(number)
      protocol         = optional(string)
      self             = optional(bool)
      security_groups  = optional(list(string))
      ipv6_cidr_blocks = optional(list(string))
      prefix_list_ids  = optional(list(string))
      description      = optional(string)
    })), [])
    egress = optional(list(object({
      cidr_blocks      = optional(list(string))
      from_port        = optional(number)
      to_port          = optional(number)
      protocol         = optional(string)
      self             = optional(bool)
      security_groups  = optional(list(string))
      ipv6_cidr_blocks = optional(list(string))
      prefix_list_ids  = optional(list(string))
      description      = optional(string)
    })), [])
  }))
  default = []
}

variable "custom_security_group_tags" {
  description = "Additional tags to apply to custom security groups"
  type        = map(string)
  default     = {}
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
  description = "List of names of internally created security groups to attach to the EKS Cluster"
  type        = list(string)
  default     = []
}

variable "default_tags" {
  description = "Default tags to apply to all resources"
  type        = map(string)
  default = {
    Terraform = "true"
  }
}