# VPC Module

A Terraform module for creating a complete VPC infrastructure for Imigrasi applications. This module provides a standardized VPC setup with public, private (app/db), and Transit Gateway subnets across 3 availability zones.

## Resources Created

### Networking

- **VPC** - Virtual Private Cloud with DNS support enabled
- **Internet Gateway** - For public internet access

### Subnets (3 Availability Zones)

- **Public subnets** - For resources that need direct internet access (load balancers, bastion hosts)
- **App subnets** - Private subnets for application workloads
- **DB subnets** - Private subnets for databases (RDS, ElastiCache)
- **TGW subnets** - For Transit Gateway connectivity to on-premises networks

### Routing

- **Public route table** - Routes to Internet Gateway
- **Private route table** - Routes to Transit Gateway for on-premises connectivity
- **TGW route table** - Dedicated routing for Transit Gateway

### Additional Resources

- **Transit Gateway attachment** - Connects VPC to central TGW
- **S3 VPC endpoint** - Gateway endpoint for S3 access without internet traffic
- **Network ACLs** - For TGW subnets (allow all traffic)

## Usage

```hcl
module "vpc" {
  source = "git::https://git.example.com/terraform-modules/networking/vpc.git?ref=v1.0.0"

  region               = "ap-southeast-3"
  env                  = "production"
  project_name         = "myapp"

  vpc_cidrs            = "10.23.48.0/22"
  public_subnet_cidrs  = ["10.23.48.0/27", "10.23.48.32/27", "10.23.48.64/27"]
  tgw_subnet_cidrs     = ["10.23.48.96/28", "10.23.48.112/28", "10.23.48.128/28"]
  db_subnet_cidrs      = ["10.23.48.160/27", "10.23.48.192/27", "10.23.48.224/27"]
  app_subnet_cidrs     = ["10.23.49.0/24", "10.23.50.0/24", "10.23.51.0/24"]

  availability_zones   = ["ap-southeast-3a", "ap-southeast-3b", "ap-southeast-3c"]
  transit_gateway_id   = "tgw-0625b2a8deebd2367"

  s3_endpoint_route_table_ids = []
}
```

## Requirements

| Name         | Version |
| ------------ | ------- |
| Terraform    | >= 1.0  |
| AWS Provider | >= 5.0  |

## Inputs

| Name                        | Description                                | Type           | Default | Required |
| --------------------------- | ------------------------------------------ | -------------- | ------- | -------- |
| region                      | AWS Region                                 | `string`       | n/a     | yes      |
| env                         | Environment (e.g., production, staging)    | `string`       | n/a     | yes      |
| project_name                | Project name (used for resource naming)    | `string`       | n/a     | yes      |
| vpc_cidrs                   | VPC CIDR block                             | `string`       | n/a     | yes      |
| public_subnet_cidrs         | Public subnet CIDR blocks (3 AZs)          | `list(string)` | n/a     | yes      |
| tgw_subnet_cidrs            | Transit Gateway subnet CIDR blocks (3 AZs) | `list(string)` | n/a     | yes      |
| db_subnet_cidrs             | Database subnet CIDR blocks (3 AZs)        | `list(string)` | n/a     | yes      |
| app_subnet_cidrs            | App subnet CIDR blocks (3 AZs)             | `list(string)` | n/a     | yes      |
| transit_gateway_id          | Central Transit Gateway ID                 | `string`       | n/a     | yes      |
| availability_zones          | List of availability zones (3 AZs)         | `list(string)` | n/a     | yes      |
| s3_endpoint_route_table_ids | Additional route table IDs for S3 endpoint | `list(string)` | `[]`    | no       |

## Outputs

| Name                   | Description                      |
| ---------------------- | -------------------------------- |
| vpc_id                 | ID of the VPC                    |
| vpc_cidr               | CIDR block of the VPC            |
| internet_gateway_id    | ID of the Internet Gateway       |
| public_subnet_ids      | List of public subnet IDs        |
| app_subnet_ids         | List of app subnet IDs           |
| db_subnet_ids          | List of database subnet IDs      |
| tgw_subnet_ids         | List of TGW subnet IDs           |
| public_route_table_id  | ID of public route table         |
| private_route_table_id | ID of private route table        |
| tgw_route_table_id     | ID of TGW route table            |
| s3_endpoint_id         | ID of S3 VPC endpoint            |
| tgw_attachment_id      | ID of Transit Gateway attachment |

## Architecture Notes

### Traffic Flow

- **Public subnets**: Internet access via IGW
- **App/DB subnets**: Private access, egress via TGW to on-premises
- **TGW subnets**: Dedicated for Transit Gateway peering

### S3 Access

S3 VPC endpoint is attached to:

- TGW route table
- Private route table
- Any additional route tables specified in `s3_endpoint_route_table_ids`

### Security

- NACLs are only configured for TGW subnets (allow all traffic)
- Security groups should be configured at the resource level (EKS, RDS, etc.)

### NAT Gateways

This module does NOT create NAT gateways. All egress traffic goes through the central Transit Gateway for on-premises connectivity.

## CIDR Allocation Pattern

VPCs are allocated from the 10.23.x.x range:

- myapp-production: 10.23.48.0/22
- cekal-production: 10.23.32.0/22
- iapi-production: 10.23.56.0/22
- myimigrasi-production: 10.23.60.0/22
- wbs-patnal-production: 10.23.68.0/22

## Authors

- Imigrasi Infrastructure Team

## License

Internal use only - Imigrasi

---

## Production Implementation Example

Below is a complete production implementation example showing how to use the VPC module in a Terragrunt-based repository.

### Terragrunt Configuration

**`terragrunt.hcl`** (root):

```hcl
terraform {
  source = "git::https://git.example.com/terraform-modules/networking/vpc.git?ref=v1.0.0"
}

# Include common configurations
include {
  path = find_in_parent_folders()
}

# Define inputs for the VPC module
inputs = {
  region               = "ap-southeast-3"
  env                  = "production"
  project_name         = "myapp"

  vpc_cidrs            = "10.23.48.0/22"
  public_subnet_cidrs  = ["10.23.48.0/27", "10.23.48.32/27", "10.23.48.64/27"]
  tgw_subnet_cidrs     = ["10.23.48.96/28", "10.23.48.112/28", "10.23.48.128/28"]
  db_subnet_cidrs      = ["10.23.48.160/27", "10.23.48.192/27", "10.23.48.224/27"]
  app_subnet_cidrs     = ["10.23.49.0/24", "10.23.50.0/24", "10.23.51.0/24"]

  availability_zones   = ["ap-southeast-3a", "ap-southeast-3b", "ap-southeast-3c"]
  transit_gateway_id   = "tgw-0625b2a8deebd2367"

  # No additional route tables for S3 endpoint (uses TGW and private RTs by default)
  s3_endpoint_route_table_ids = []
}
```

**`../terragrunt.hcl`** (parent, for GitLab state backend):

```hcl
# GitLab HTTP backend configuration
remote_state {
  backend = "http"

  config = {
    address        = "https://git.example.com/api/v4/projects/${get_env("GITLAB_PROJECT_ID")}/terraform/state/myapp-vpc"
    lock_address   = "https://git.example.com/api/v4/projects/${get_env("GITLAB_PROJECT_ID")}/terraform/state/myapp-vpc/lock"
    unlock_address = "https://git.example.com/api/v4/projects/${get_env("GITLAB_PROJECT_ID")}/terraform/state/myapp-vpc/lock"
    username       = get_env("TF_USERNAME")
    password       = get_env("TF_PASSWORD")
    lock_method    = "POST"
    unlock_method  = "DELETE"
    retry_wait_min = 5
  }
}

# AWS provider configuration
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite"

  contents = <<EOF
provider "aws" {
  region = "ap-southeast-3"

  # Use Terraform assume role for production
  assume_role {
    role_arn = "arn:aws:iam::123456789012:role/terraform-myapp-prod"
  }
}
EOF
}
```

### Using VPC Outputs in Other Modules

**`../eks/terragrunt.hcl`** (EKS module consuming VPC outputs):

```hcl
terraform {
  source = "git::https://git.example.com/terraform-modules/compute/eks.git?ref=v1.0.0"
}

include {
  path = find_in_parent_folders()
}

# Get VPC module outputs
dependency "vpc" {
  config_path = "../vpc"
}

inputs = {
  # Use VPC outputs
  vpc_id            = dependency.vpc.outputs.vpc_id
  subnet_ids        = dependency.vpc.outputs.app_subnet_ids
  cluster_name      = "myapp-production"
  cluster_version   = "1.29"
  # ... other EKS inputs
}
```

**`../rds/terragrunt.hcl`** (RDS module consuming VPC outputs):

```hcl
terraform {
  source = "git::https://git.example.com/terraform-modules/database/rds.git?ref=v1.0.0"
}

include {
  path = find_in_parent_folders()
}

# Get VPC module outputs
dependency "vpc" {
  config_path = "../vpc"
}

inputs = {
  # Use VPC outputs
  vpc_id             = dependency.vpc.outputs.vpc_id
  db_subnet_ids      = dependency.vpc.outputs.db_subnet_ids
  db_instance_class  = "db.t3.large"
  # ... other RDS inputs
}
```

### Directory Structure

```
myapp-production/
├── terragrunt.hcl                    # Root configuration
├── vpc/
│   └── terragrunt.hcl                # VPC module configuration
├── eks/
│   └── terragrunt.hcl                # EKS module (consumes VPC outputs)
├── rds/
│   └── terragrunt.hcl                # RDS module (consumes VPC outputs)
└── elasticache/
    └── terragrunt.hcl                # ElastiCache module (consumes VPC outputs)
```

### Running Terraform

```bash
# Initialize and plan VPC
cd vpc
terragrunt init
terragrunt plan

# Apply VPC
terragrunt apply

# Deploy all modules in parallel from root
cd ..
terragrunt run-all plan
terragrunt run-all apply
```
