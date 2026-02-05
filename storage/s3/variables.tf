variable "buckets" {
  description = "Map of S3 buckets to create"
  type = map(object({
    bucket_name       = string
    versioning_status = string
    sse_algorithm     = string
    kms_key_id        = optional(string)
    policy            = optional(string)
    force_destroy     = optional(bool, false)
    
    # Optional lifecycle rules
    lifecycle_rules = optional(list(object({
      id     = string
      status = optional(string, "Enabled")
      
      filter = optional(object({
        prefix                   = optional(string)
        object_size_greater_than = optional(number)
        object_size_less_than    = optional(number)
        tags                     = optional(map(string))
      }))
      
      expiration = optional(object({
        days                         = optional(number)
        expired_object_delete_marker = optional(bool)
      }))
      
      transitions = optional(list(object({
        days          = number
        storage_class = string
      })), [])
      
      noncurrent_version_expiration = optional(object({
        noncurrent_days = number
      }))
      
      noncurrent_version_transitions = optional(list(object({
        noncurrent_days = number
        storage_class   = string
      })), [])
    })), [])
    
    # Optional CORS
    cors_rule = optional(list(object({
      allowed_headers = optional(list(string))
      allowed_methods = list(string)
      allowed_origins = list(string)
      expose_headers  = optional(list(string))
      max_age_seconds = optional(number)
    })), [])
    
    tags = optional(map(string), {})
  }))
}

variable "default_kms_key_id" {
  description = "Default KMS key ID for SSE-KMS encryption"
  type        = string
  default     = null
}
