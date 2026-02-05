# VPC Module Outputs

output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.igw.id
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = aws_subnet.public[*].id
}

output "app_subnet_ids" {
  description = "IDs of app subnets"
  value       = aws_subnet.app[*].id
}

output "db_subnet_ids" {
  description = "IDs of database subnets"
  value       = aws_subnet.db[*].id
}

output "tgw_subnet_ids" {
  description = "IDs of TGW subnets"
  value       = aws_subnet.tgw[*].id
}

output "public_route_table_id" {
  description = "ID of public route table"
  value       = aws_route_table.public.id
}

output "private_route_table_id" {
  description = "ID of private route table"
  value       = aws_route_table.private.id
}

output "tgw_route_table_id" {
  description = "ID of TGW route table"
  value       = aws_route_table.tgw.id
}

output "s3_endpoint_id" {
  description = "ID of S3 VPC endpoint"
  value       = aws_vpc_endpoint.s3.id
}

output "tgw_attachment_id" {
  description = "ID of Transit Gateway attachment"
  value       = aws_ec2_transit_gateway_vpc_attachment.tgw_attachment.id
}

# -----------------------------------------------------------------------------
# GitLab CI/CD Integration Outputs
# -----------------------------------------------------------------------------
output "gitlab_oidc_provider_arn" {
  description = "ARN of the GitLab OIDC provider"
  value       = aws_iam_openid_connect_provider.gitlab.arn
}

output "gitlab_deployment_role_arn" {
  description = "ARN of the GitLab deployment role"
  value       = aws_iam_role.gitlab_deployment.arn
}

output "gitlab_deployment_policy_arn" {
  description = "ARN of the GitLab deployment policy"
  value       = aws_iam_policy.gitlab_deployment.arn
}