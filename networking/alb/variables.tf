variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "env" {
  description = "Environment name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where the ALB will be deployed"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for the ALB"
  type        = list(string)
}

variable "security_group_ids" {
  description = "List of security group IDs for the ALB"
  type        = list(string)
}

variable "certificate_arn" {
  description = "Default ARN of the ACM certificate for HTTPS listeners"
  type        = string
  default     = null
}

variable "default_tags" {
  description = "Default tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "idle_timeout" {
  description = "Idle timeout for the ALB in seconds"
  type        = number
  default     = 60
}

variable "access_logs_enabled" {
  description = "Enable access logs for the ALB"
  type        = bool
  default     = false
}

variable "access_logs_bucket" {
  description = "S3 bucket name for storing access logs"
  type        = string
  default     = null
}

variable "access_logs_prefix" {
  description = "Prefix for access log objects in S3 bucket"
  type        = string
  default     = null
}

# ---------------------------------------------------------------------------------------------------------------------
# TARGET GROUPS & ATTACHMENTS
# ---------------------------------------------------------------------------------------------------------------------

variable "target_groups" {
  description = "Map of target group configurations"
  type = map(object({
    port              = number
    protocol          = optional(string, "HTTP")
    path              = optional(string, "/")
    matcher           = optional(string, "200-399")
    interval          = optional(number, 30)
    timeout           = optional(number, 5)
    healthy_threshold = optional(number, 2)
    unhealthy_threshold = optional(number, 3)
  }))
  default = {}
}

variable "target_group_attachments" {
  description = "Map of target group attachments (target_group_key => list of instance_ids)"
  type        = map(list(string))
  default     = {}
}

# ---------------------------------------------------------------------------------------------------------------------
# LISTENERS & RULES
# ---------------------------------------------------------------------------------------------------------------------

variable "listeners" {
  description = "Map of listener configurations"
  type = map(object({
    port            = number
    protocol        = string
    certificate_arn = optional(string) # Overrides var.certificate_arn
    ssl_policy      = optional(string, "ELBSecurityPolicy-2016-08")
    default_action  = optional(object({
      type         = optional(string, "fixed-response")
      content_type = optional(string, "text/plain")
      message_body = optional(string, "Not Found")
      status_code  = optional(string, "404")
      target_group_key = optional(string) # If type is forward
    }))
  }))
  default = {
    http = {
      port     = 80
      protocol = "HTTP"
    }
    https = {
      port     = 443
      protocol = "HTTPS"
    }
  }
}

variable "rules" {
  description = "Map of listener rules"
  type = map(object({
    listener_key     = string # Matches key in var.listeners
    priority         = number
    target_group_key = string
    host_headers     = optional(list(string))
    path_patterns    = optional(list(string))
  }))
  default = {}
}

# ---------------------------------------------------------------------------------------------------------------------
# TRANSFORMS
# ---------------------------------------------------------------------------------------------------------------------

variable "transforms" {
  description = "Transforms to apply to listener rules"
  type = map(object({
    type = string
    url_rewrite_config = optional(object({
      rewrite = object({
        regex   = string
        replace = string
      })
    }))
    host_header_rewrite_config = optional(object({
      rewrite = object({
        regex   = string
        replace = string
      })
    }))
  }))
  default = {}
}