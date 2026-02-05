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
# S3 Bucket Configuration
########################################

variable "buckets" {
  description = "Map of S3 buckets to create"
  type = map(object({
    bucket_name             = optional(string, null)
    force_destroy           = optional(bool, false)
    object_ownership        = optional(string, "BucketOwnerEnforced")
    versioning_status       = optional(string, "Disabled")
    request_payer           = optional(string, "BucketOwner")
    block_public_acls       = optional(bool, true)
    block_public_policy     = optional(bool, true)
    ignore_public_acls      = optional(bool, true)
    restrict_public_buckets = optional(bool, true)
    sse_algorithm           = optional(string, "AES256")
    kms_key_id              = optional(string, null)
    bucket_key_enabled      = optional(bool, true)
    acl                     = optional(string, null)
    grant = optional(list(object({
      permission = string
      id         = optional(string, null)
      type       = optional(string, "CanonicalUser")
      uri        = optional(string, null)
      email      = optional(string, null)
    })), [])
    owner_id = optional(string, null)
    policy   = optional(string, null)
    logging = optional(object({
      target_bucket = optional(string, null)
      target_prefix = optional(string, "")
    }), null)
    website = optional(object({
      index_document = optional(string, null)
      error_document = optional(string, "error.html")
      routing_rules  = optional(any, null)
    }), null)
    lifecycle_rules = optional(list(object({
      id         = optional(string, null)
      status     = optional(string, "Enabled")
      filter     = optional(map(any), {})
      expiration = optional(map(any), {})
      transitions = optional(list(object({
        days          = number
        storage_class = string
      })), [])
      noncurrent_version_expiration = optional(map(any), {})
      noncurrent_version_transitions = optional(list(object({
        noncurrent_days = number
        storage_class   = string
      })), [])
      abort_incomplete_multipart_upload = optional(map(any), {})
    })), [])
    cors_rules = optional(list(object({
      allowed_headers = list(string)
      allowed_methods = list(string)
      allowed_origins = list(string)
      expose_headers  = optional(list(string), null)
      max_age_seconds = optional(number, null)
    })), [])
    tags = optional(map(string), {})
  }))
  default = {}
}

########################################
# Common Configuration
########################################

variable "default_kms_key_id" {
  description = "Default KMS key ID for bucket encryption"
  type        = string
  default     = null
}

variable "default_tags" {
  description = "Default tags to apply to all buckets"
  type        = map(string)
  default = {
    Terraform = "true"
  }
}
