################################################################################
# Cluster Outputs
################################################################################

output "cluster_name" {
  description = "The name of the EKS cluster"
  value       = module.eks.cluster_name
}

output "cluster_arn" {
  description = "The ARN of the EKS cluster"
  value       = module.eks.cluster_arn
}

output "cluster_endpoint" {
  description = "Endpoint for the EKS cluster API server"
  value       = module.eks.cluster_endpoint
}

output "cluster_certificate_authority_data" {
  description = "Base64 encoded certificate data for the cluster"
  value       = module.eks.cluster_certificate_authority_data
}

output "cluster_version" {
  description = "The Kubernetes version of the cluster"
  value       = module.eks.cluster_version
}

################################################################################
# Security Group Outputs
################################################################################

output "cluster_security_group_id" {
  description = "Security group ID attached to the EKS cluster"
  value       = module.eks.cluster_security_group_id
}

output "node_security_group_id" {
  description = "Security group ID attached to EKS nodes"
  value       = module.eks.node_security_group_id
}

output "custom_security_group_ids" {
  description = "Map of custom security group IDs"
  value       = { for k, v in aws_security_group.custom : k => v.id }
}

################################################################################
# IAM Outputs
################################################################################

output "cluster_iam_role_arn" {
  description = "IAM role ARN of the EKS cluster"
  value       = module.eks.cluster_iam_role_arn
}

output "node_iam_role_arn" {
  description = "IAM role ARN for EKS Auto Mode nodes"
  value       = try(module.eks.eks_auto_node_iam_role_arn, null)
}

output "pod_identity_role_arns" {
  description = "Map of Pod Identity IAM role ARNs"
  value       = { for k, v in aws_iam_role.pod_identity : k => v.arn }
}

################################################################################
# OIDC Outputs
################################################################################

output "oidc_provider" {
  description = "The OpenID Connect identity provider (issuer URL without 'https://')"
  value       = module.eks.oidc_provider
}

output "oidc_provider_arn" {
  description = "The ARN of the OIDC Provider"
  value       = module.eks.oidc_provider_arn
}
