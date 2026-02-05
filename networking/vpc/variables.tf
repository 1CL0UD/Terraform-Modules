variable "region" {
  description = "AWS Region"
  type        = string
}

variable "env" {
  description = "Environment"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "vpc_cidrs" {
  description = "VPC CIDR block"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDR blocks"
  type        = list(string)
}

variable "tgw_subnet_cidrs" {
  description = "Transit Gateway subnet CIDR blocks"
  type        = list(string)
}

variable "db_subnet_cidrs" {
  description = "Database subnet CIDR blocks"
  type        = list(string)
}

variable "app_subnet_cidrs" {
  description = "App subnet CIDR blocks"
  type        = list(string)
}

variable "transit_gateway_id" {
  description = "Transit Gateway ID"
  type        = string
}

variable "s3_endpoint_route_table_ids" {
  description = "Additional route table IDs for S3 VPC endpoint"
  type        = list(string)
  default     = []
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
}

# -----------------------------------------------------------------------------
# GitLab CI/CD Integration
# -----------------------------------------------------------------------------
variable "gitlab_allowed_subjects" {
  description = "List of GitLab project paths/refs allowed to assume the deployment role"
  type        = list(string)
  default     = []
}