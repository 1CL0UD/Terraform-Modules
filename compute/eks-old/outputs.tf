########################################
# EKS Cluster Outputs
########################################

output "cluster_id" {
  description = "The ID of the EKS cluster"
  value       = aws_eks_cluster.main.id
}

output "cluster_arn" {
  description = "The Amazon Resource Name (ARN) of the cluster"
  value       = aws_eks_cluster.main.arn
}

output "cluster_name" {
  description = "The name of the EKS cluster"
  value       = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  description = "The endpoint for your Kubernetes API server"
  value       = aws_eks_cluster.main.endpoint
}

output "cluster_certificate_authority_data" {
  description = "The Kubernetes cluster certificate authority data"
  value       = aws_eks_cluster.main.certificate_authority[0].data
}

output "cluster_status" {
  description = "The status of the EKS cluster"
  value       = aws_eks_cluster.main.status
}

output "cluster_version" {
  description = "The Kubernetes server version of the cluster"
  value       = aws_eks_cluster.main.version
}

output "cluster_platform_version" {
  description = "The platform version for the cluster"
  value       = aws_eks_cluster.main.platform_version
}

########################################
# Cluster Networking Outputs
########################################

output "cluster_security_group_id" {
  description = "Security group ID attached to the EKS cluster"
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}

output "cluster_security_group_arn" {
  description = "Security group ARN attached to the EKS cluster"
  value       = aws_security_group.cluster.arn
}

output "vpc_id" {
  description = "VPC ID associated with the cluster"
  value       = aws_eks_cluster.main.vpc_config[0].vpc_id
}

output "cluster_subnet_ids" {
  description = "Subnet IDs associated with the cluster"
  value       = aws_eks_cluster.main.vpc_config[0].subnet_ids
}

output "cluster_service_ipv4_cidr" {
  description = "The CIDR block to assign Kubernetes service IP addresses from"
  value       = aws_eks_cluster.main.kubernetes_network_config[0].service_ipv4_cidr
}

########################################
# IAM Role Outputs
########################################

output "cluster_role_arn" {
  description = "IAM role ARN for the EKS cluster"
  value       = aws_iam_role.cluster.arn
}

output "cluster_role_name" {
  description = "IAM role name for the EKS cluster"
  value       = aws_iam_role.cluster.name
}

output "node_role_arn" {
  description = "IAM role ARN for EKS nodes"
  value       = aws_iam_role.node.arn
}

output "node_role_name" {
  description = "IAM role name for EKS nodes"
  value       = aws_iam_role.node.name
}

########################################
# OIDC Provider Outputs
########################################

output "cluster_oidc_issuer_url" {
  description = "The URL on the EKS cluster OIDC Issuer"
  value       = try(aws_eks_cluster.main.identity[0].oidc[0].issuer, null)
}

output "oidc_provider_arn" {
  description = "ARN of the IAM OpenID Connect Provider"
  value       = try(aws_iam_openid_connect_provider.eks[0].arn, null)
}

########################################
# EKS Pod Identity Outputs
########################################

output "pod_identity_role_arn" {
  description = "IAM role ARN for EKS Pod Identity"
  value       = try(aws_iam_role.eks_pod_identity[0].arn, null)
}

output "pod_identity_role_name" {
  description = "IAM role name for EKS Pod Identity"
  value       = try(aws_iam_role.eks_pod_identity[0].name, null)
}

########################################
# Custom Security Group Outputs
########################################

output "custom_security_group_ids" {
  description = "List of custom security group IDs"
  value       = aws_security_group.custom[*].id
}

output "custom_security_group_arns" {
  description = "List of custom security group ARNs"
  value       = aws_security_group.custom[*].arn
}
