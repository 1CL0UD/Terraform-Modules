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
# VPC Origins Configuration
########################################

variable "vpc_origins" {
  description = "Map of VPC origins to create"
  type = map(object({
    name                   = string
    arn                    = string
    http_port              = optional(number, 80)
    https_port             = optional(number, 443)
    origin_protocol_policy = optional(string, "match-viewer")
    origin_ssl_protocols   = optional(list(string), ["TLSv1.2"])
    tags                   = optional(map(string), {})
  }))
  default = {}
}

########################################
# CloudFront Distributions Configuration
########################################

variable "distributions" {
  description = "Map of CloudFront distributions to create"
  type = map(object({
    enabled                    = optional(bool, true)
    comment                    = optional(string, null)
    is_ipv6_enabled            = optional(bool, false)
    http_version               = optional(string, "http2and3")
    price_class                = optional(string, "PriceClass_200")
    aliases                    = optional(list(string), [])
    viewer_protocol_policy     = optional(string, "allow-all")
    acm_certificate_arn        = optional(string, null)
    allowed_methods            = optional(list(string), ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"])
    cached_methods             = optional(list(string), ["GET", "HEAD"])
    compress                   = optional(bool, true)
    cache_policy_id            = optional(string, null)
    origin_request_policy_id   = optional(string, null)
    response_headers_policy_id = optional(string, null)
    origins = list(object({
      domain_name          = string
      origin_id            = string
      vpc_origin_key       = optional(string, null)
      http_port            = optional(number, 80)
      https_port           = optional(number, 443)
      origin_ssl_protocols = optional(list(string), ["TLSv1.2"])
    }))
    default_origin_id = string
    ordered_cache_behaviors = optional(list(object({
      path_pattern               = string
      target_origin_id           = string
      cache_policy_id            = optional(string, null)
      origin_request_policy_id   = optional(string, null)
      response_headers_policy_id = optional(string, null)
    })), [])
    geo_restriction = optional(map(any), {})
    tags            = optional(map(string), {})
  }))
  default = {}
}

########################################
# Security Configuration
########################################

variable "web_acl_id" {
  description = "WAF Web ACL ARN"
  type        = string
  default     = null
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
