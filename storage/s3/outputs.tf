################################################################################
# Bucket Outputs
################################################################################

output "bucket_ids" {
  description = "Map of bucket keys to bucket IDs"
  value       = { for k, v in module.s3 : k => v.s3_bucket_id }
}

output "bucket_arns" {
  description = "Map of bucket keys to bucket ARNs"
  value       = { for k, v in module.s3 : k => v.s3_bucket_arn }
}

output "bucket_names" {
  description = "Map of bucket keys to bucket names"
  value       = { for k, v in module.s3 : k => v.s3_bucket_id }
}

output "bucket_regional_domain_names" {
  description = "Map of bucket keys to regional domain names"
  value       = { for k, v in module.s3 : k => v.s3_bucket_bucket_regional_domain_name }
}

output "buckets" {
  description = "Map of all bucket details"
  value = {
    for k, v in module.s3 : k => {
      id                   = v.s3_bucket_id
      arn                  = v.s3_bucket_arn
      name                 = v.s3_bucket_id
      region               = v.s3_bucket_region
      regional_domain_name = v.s3_bucket_bucket_regional_domain_name
    }
  }
}
