########################################
# S3 Buckets
########################################

resource "aws_s3_bucket" "this" {
  for_each = var.buckets

  bucket        = each.value.bucket_name != null ? each.value.bucket_name : "${var.project_name}-${var.env}-${each.key}"
  force_destroy = lookup(each.value, "force_destroy", false)

  tags = merge(
    {
      Name = each.value.bucket_name != null ? each.value.bucket_name : "${var.project_name}-${var.env}-${each.key}"
    },
    var.default_tags,
    lookup(each.value, "tags", {})
  )
}

########################################
# S3 Bucket Ownership Controls
########################################

resource "aws_s3_bucket_ownership_controls" "this" {
  for_each = var.buckets

  bucket = aws_s3_bucket.this[each.key].id

  rule {
    object_ownership = lookup(each.value, "object_ownership", "BucketOwnerEnforced")
  }
}

########################################
# S3 Bucket Public Access Block
########################################

resource "aws_s3_bucket_public_access_block" "this" {
  for_each = var.buckets

  bucket = aws_s3_bucket.this[each.key].id

  block_public_acls       = lookup(each.value, "block_public_acls", true)
  block_public_policy     = lookup(each.value, "block_public_policy", true)
  ignore_public_acls      = lookup(each.value, "ignore_public_acls", true)
  restrict_public_buckets = lookup(each.value, "restrict_public_buckets", true)
}

########################################
# S3 Bucket Server-Side Encryption
########################################

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  for_each = var.buckets

  bucket = aws_s3_bucket.this[each.key].id

  dynamic "rule" {
    for_each = [true]
    content {
      apply_server_side_encryption_by_default {
        sse_algorithm = lookup(each.value, "sse_algorithm", "AES256")
        kms_master_key_id = lookup(each.value, "kms_key_id", var.default_kms_key_id)
      }
      bucket_key_enabled = lookup(each.value, "bucket_key_enabled", true)
    }
  }
}

########################################
# S3 Bucket Versioning
########################################

resource "aws_s3_bucket_versioning" "this" {
  for_each = var.buckets

  bucket = aws_s3_bucket.this[each.key].id

  versioning_configuration {
    status = lookup(each.value, "versioning_status", "Disabled")
  }
}

########################################
# S3 Bucket Request Payment Configuration
########################################

resource "aws_s3_bucket_request_payment_configuration" "this" {
  for_each = var.buckets

  bucket = aws_s3_bucket.this[each.key].id
  payer  = lookup(each.value, "request_payer", "BucketOwner")
}

########################################
# S3 Bucket Lifecycle Configuration
########################################

resource "aws_s3_bucket_lifecycle_configuration" "this" {
  for_each = {
    for key, bucket in var.buckets : key => bucket
    if lookup(bucket, "lifecycle_rules", null) != null && length(lookup(bucket, "lifecycle_rules", [])) > 0
  }

  bucket = aws_s3_bucket.this[each.key].id

  dynamic "rule" {
    for_each = lookup(each.value, "lifecycle_rules", [])
    content {
      id     = lookup(rule.value, "id", rule.key)
      status = lookup(rule.value, "status", "Enabled")

      dynamic "filter" {
        for_each = lookup(rule.value, "filter", {}) != {} ? [lookup(rule.value, "filter", {})] : []
        content {
          prefix                   = lookup(filter.value, "prefix", null)
          object_size_greater_than = lookup(filter.value, "object_size_greater_than", null)
          object_size_less_than    = lookup(filter.value, "object_size_less_than", null)

          dynamic "tag" {
            for_each = lookup(filter.value, "tags", {})
            content {
              key   = tag.key
              value = tag.value
            }
          }
        }
      }

      dynamic "expiration" {
        for_each = lookup(rule.value, "expiration", {}) != {} ? [lookup(rule.value, "expiration", {})] : []
        content {
          days                         = lookup(expiration.value, "days", null)
          expired_object_delete_marker = lookup(expiration.value, "expired_object_delete_marker", null)
        }
      }

      dynamic "transition" {
        for_each = lookup(rule.value, "transitions", [])
        content {
          days          = transition.value.days
          storage_class = transition.value.storage_class
        }
      }

      dynamic "noncurrent_version_expiration" {
        for_each = lookup(rule.value, "noncurrent_version_expiration", {}) != {} ? [lookup(rule.value, "noncurrent_version_expiration", {})] : []
        content {
          noncurrent_days = lookup(noncurrent_version_expiration.value, "noncurrent_days", null)
        }
      }

      dynamic "noncurrent_version_transition" {
        for_each = lookup(rule.value, "noncurrent_version_transitions", [])
        content {
          noncurrent_days = noncurrent_version_transition.value.noncurrent_days
          storage_class   = noncurrent_version_transition.value.storage_class
        }
      }

      dynamic "abort_incomplete_multipart_upload" {
        for_each = lookup(rule.value, "abort_incomplete_multipart_upload", {}) != {} ? [lookup(rule.value, "abort_incomplete_multipart_upload", {})] : []
        content {
          days_after_initiation = lookup(abort_incomplete_multipart_upload.value, "days_after_initiation", null)
        }
      }
    }
  }
}

########################################
# S3 Bucket Policy
########################################

resource "aws_s3_bucket_policy" "this" {
  for_each = {
    for key, bucket in var.buckets : key => bucket
    if lookup(bucket, "policy", null) != null
  }

  bucket = aws_s3_bucket.this[each.key].id
  policy = each.value.policy
}

########################################
# Data Sources
########################################

data "aws_canonical_user_id" "current" {}
