########################################
# S3 Bucket Outputs
########################################

output "bucket_ids" {
  description = "List of S3 bucket IDs"
  value       = [for bucket in aws_s3_bucket.this : bucket.id]
}

output "bucket_arns" {
  description = "List of S3 bucket ARNs"
  value       = { for key, bucket in aws_s3_bucket.this : key => bucket.arn }
}

output "bucket_names" {
  description = "List of S3 bucket names"
  value       = { for key, bucket in aws_s3_bucket.this : key => bucket.bucket }
}

output "bucket_regional_domain_names" {
  description = "List of S3 bucket regional domain names"
  value       = { for key, bucket in aws_s3_bucket.this : key => bucket.bucket_regional_domain_name }
}

output "buckets" {
  description = "Map of S3 buckets with all attributes"
  value = {
    for key, bucket in aws_s3_bucket.this : key => {
      id                   = bucket.id
      arn                  = bucket.arn
      name                 = bucket.bucket
      region               = bucket.region
      regional_domain_name = bucket.bucket_regional_domain_name
    }
  }
}
