########################################
# CloudFront VPC Origin Outputs
########################################

output "vpc_origin_ids" {
  description = "List of CloudFront VPC origin IDs"
  value       = [for origin in aws_cloudfront_vpc_origin.this : origin.id]
}

output "vpc_origin_arns" {
  description = "List of CloudFront VPC origin ARNs"
  value       = [for origin in aws_cloudfront_vpc_origin.this : origin.arn]
}

output "vpc_origins" {
  description = "Map of CloudFront VPC origins"
  value = {
    for key, origin in aws_cloudfront_vpc_origin.this : key => {
      id  = origin.id
      arn = origin.arn
    }
  }
}

########################################
# CloudFront Distribution Outputs
########################################

output "distribution_ids" {
  description = "List of CloudFront distribution IDs"
  value       = [for dist in aws_cloudfront_distribution.this : dist.id]
}

output "distribution_arns" {
  description = "List of CloudFront distribution ARNs"
  value       = [for dist in aws_cloudfront_distribution.this : dist.arn]
}

output "distribution_domain_names" {
  description = "List of CloudFront distribution domain names"
  value       = [for dist in aws_cloudfront_distribution.this : dist.domain_name]
}

output "distributions" {
  description = "Map of CloudFront distributions"
  value = {
    for key, dist in aws_cloudfront_distribution.this : key => {
      id            = dist.id
      arn           = dist.arn
      domain_name   = dist.domain_name
      status        = dist.status
      last_modified = dist.last_modified_time
    }
  }
}
