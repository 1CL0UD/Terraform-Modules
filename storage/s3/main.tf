################################################################################
# S3 Buckets (using terraform-aws-modules/s3-bucket)
################################################################################

module "s3" {
  for_each = var.buckets
  source   = "terraform-aws-modules/s3-bucket/aws"
  version  = "4.2.2"

  bucket        = each.value.bucket_name
  force_destroy = each.value.force_destroy

  # Versioning
  versioning = {
    enabled = each.value.versioning_status == "Enabled"
  }

  # Server-side encryption
  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm     = each.value.sse_algorithm
        kms_master_key_id = each.value.sse_algorithm == "aws:kms" ? coalesce(each.value.kms_key_id, var.default_kms_key_id) : null
      }
      bucket_key_enabled = true
    }
  }

  # Public access block (security best practice)
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  # Bucket policy (if provided)
  attach_policy = each.value.policy != null
  policy        = each.value.policy

  # Ownership controls
  control_object_ownership = true
  object_ownership         = "BucketOwnerEnforced"

  # Lifecycle rules (if provided)
  lifecycle_rule = each.value.lifecycle_rules

  # CORS (if provided)
  cors_rule = each.value.cors_rule

  tags = merge(
    {
      Name      = each.value.bucket_name
      Terraform = "true"
    },
    each.value.tags
  )
}
