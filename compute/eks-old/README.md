# EKS Module

A Terraform module for creating Amazon EKS (Elastic Kubernetes Service) clusters with Auto Mode support. This module provides a standardized EKS setup with comprehensive IAM roles, security groups, access management, and optional features like OIDC provider for IRSA and EKS Pod Identity. The module is designed for production use with GitLab CI/CD integration and follows AWS best practices for security and access control.

## Resources Created

### Cluster Resources

- **EKS Cluster** - Auto Mode enabled cluster with automatic node management
- **EKS OIDC Root CA Certificate** - Certificate for OIDC provider verification

### IAM Resources

- **EKS Cluster Role** - IAM role for cluster operations with Auto Mode policies
- **EKS Cluster Custom Policy** - Custom policy for Auto Mode compute, storage, networking, and load balancing operations
- **EKS Node Role** - IAM role for EC2 instances to connect to the cluster
- **EKS Pod Identity Role** (optional) - IAM role for EKS Pod Identity associations
- **EKS Pod Identity Policy** (optional) - Custom IAM policy for Pod Identity permissions

### Security Resources

- **EKS Cluster Security Group** - Default security group for cluster with configurable inbound rules
- **Custom Security Groups** (optional) - Additional security groups for specific use cases

### Access Resources

- **EKS Admin Access Entry** (optional) - Admin access with AmazonEKSClusterAdminPolicy
- **EKS GitLab Access Entry** (optional) - GitLab CI/CD access with AmazonEKSClusterAdminPolicy
- **EKS Node Access Entry** - EC2 node access with AmazonEKSAutoNodePolicy
- **Access Policy Associations** - Policies attached to each access entry

### Optional Resources

- **IAM OpenID Connect Provider** - Enables IRSA (IAM Roles for Service Accounts)
- **EKS Pod Identity Association** (optional) - Associates Pod Identity role with Kubernetes service account

## Usage

```hcl
module "eks" {
  source = "git::https://git.example.com/terraform-modules/compute/eks.git?ref=v1.0.0"

  project_name = "myapp"
  env          = "production"

  vpc_id     = module.vpc.vpc_id
  subnet_ids  = module.vpc.app_subnet_ids

  admin_arn = "arn:aws:iam::123456789012:user/admin"
  gitlab_arn = "arn:aws:iam::123456789012:role/gitlab-ci"
}
```

## Requirements

| Name         | Version |
| ------------ | ------- |
| Terraform    | >= 1.2  |
| AWS Provider | >= 6.5  |
| TLS Provider | >= 4.0  |

## Required Inputs

| Name         | Description                                  | Type           |
| ------------ | -------------------------------------------- | -------------- |
| project_name | Name of the project                          | `string`       |
| env          | Environment name (e.g., production, staging) | `string`       |
| vpc_id       | VPC ID where the EKS cluster will be created | `string`       |
| subnet_ids   | List of subnet IDs for the EKS cluster       | `list(string)` |

## Optional Inputs

| Name                         | Description                                                         | Type                                                   | Default                                                               |
| ---------------------------- | ------------------------------------------------------------------- | ------------------------------------------------------ | --------------------------------------------------------------------- |
| cluster_version              | Kubernetes version for the EKS cluster                              | `string`                                               | `"1.34"`                                                              |
| authentication_mode          | Authentication mode for the EKS cluster (API or API_AND_CONFIG_MAP) | `string`                                               | `"API"`                                                               |
| endpoint_private_access      | Indicates whether the private API server endpoint is enabled        | `bool`                                                 | `true`                                                                |
| endpoint_public_access       | Indicates whether the public API server endpoint is enabled         | `bool`                                                 | `true`                                                                |
| public_access_cidrs          | CIDR blocks allowed to access the public EKS API endpoint           | `list(string)`                                         | `["0.0.0.0/0"]`                                                       |
| service_ipv4_cidr            | The CIDR block to assign Kubernetes service IP addresses from       | `string`                                               | `"172.20.0.0/16"`                                                     |
| cluster_log_types            | List of desired control plane logging types                         | `list(string)`                                         | `["api", "audit", "authenticator", "controllerManager", "scheduler"]` |
| zonal_shift_enabled          | Whether zonal shift is enabled                                      | `bool`                                                 | `true`                                                                |
| cluster_inbound_cidr_blocks  | CIDR blocks allowed for inbound traffic to EKS cluster              | `list(string)`                                         | `["0.0.0.0/0"]`                                                       |
| cluster_security_group_ids   | List of additional security group IDs to attach to the EKS cluster  | `list(string)`                                         | `null`                                                                |
| cluster_role_name            | Name for the EKS cluster IAM role                                   | `string`                                               | `"AmazonEKSAutoClusterRole"`                                          |
| node_role_name               | Name for the EKS node IAM role                                      | `string`                                               | `"AmazonEKSAutoNodeRole"`                                             |
| admin_arn                    | ARN of the admin IAM principal for EKS access entry                 | `string`                                               | `null`                                                                |
| create_admin_access_entry    | Whether to create admin access entry                                | `bool`                                                 | `false`                                                               |
| gitlab_arn                   | ARN of the GitLab IAM principal for EKS access entry                | `string`                                               | `null`                                                                |
| create_oidc_provider         | Whether to create IAM OpenID Connect provider                       | `bool`                                                 | `true`                                                                |
| pod_identity_enabled         | Whether to enable EKS Pod Identity                                  | `bool`                                                 | `false`                                                               |
| pod_identity_namespace       | Kubernetes namespace for EKS Pod Identity                           | `string`                                               | `"default"`                                                           |
| pod_identity_service_account | Kubernetes service account for EKS Pod Identity                     | `string`                                               | `""`                                                                  |
| pod_identity_policy          | IAM policy statements for EKS Pod Identity role                     | `list(object({ sid, effect, actions, resources }))`    | `null`                                                                |
| custom_security_groups       | List of custom security groups to create                            | `list(object({ name, description, ingress, egress }))` | `[]`                                                                  |
| custom_security_group_tags   | Additional tags to apply to custom security groups                  | `map(string)`                                          | `{}`                                                                  |

## Outputs

| Name                               | Description                                                   |
| ---------------------------------- | ------------------------------------------------------------- |
| cluster_id                         | The ID of EKS cluster                                         |
| cluster_arn                        | The Amazon Resource Name (ARN) of cluster                     |
| cluster_name                       | The name of EKS cluster                                       |
| cluster_endpoint                   | The endpoint for your Kubernetes API server                   |
| cluster_certificate_authority_data | The Kubernetes cluster certificate authority data             |
| cluster_status                     | The status of EKS cluster                                     |
| cluster_version                    | The Kubernetes server version of cluster                      |
| cluster_platform_version           | The platform version for cluster                              |
| cluster_security_group_id          | Security group ID attached to EKS cluster                     |
| cluster_security_group_arn         | Security group ARN attached to EKS cluster                    |
| vpc_id                             | VPC ID associated with cluster                                |
| cluster_subnet_ids                 | Subnet IDs associated with cluster                            |
| cluster_service_ipv4_cidr          | The CIDR block to assign Kubernetes service IP addresses from |
| cluster_role_arn                   | IAM role ARN for EKS cluster                                  |
| cluster_role_name                  | IAM role name for EKS cluster                                 |
| node_role_arn                      | IAM role ARN for EKS nodes                                    |
| node_role_name                     | IAM role name for EKS nodes                                   |
| cluster_oidc_issuer_url            | The URL on the EKS cluster OIDC Issuer                        |
| oidc_provider_arn                  | ARN of IAM OpenID Connect Provider                            |
| pod_identity_role_arn              | IAM role ARN for EKS Pod Identity                             |
| pod_identity_role_name             | IAM role name for EKS Pod Identity                            |
| custom_security_group_ids          | List of custom security group IDs                             |
| custom_security_group_arns         | List of custom security group ARNs                            |

## Architecture Notes

### EKS Auto Mode

EKS Auto Mode automatically manages node infrastructure, eliminating the need for manual node groups and node pools. The module creates an IAM role with custom policies that allow EKS to create and manage EC2 instances, EBS volumes, security groups, and load balancers on your behalf.

### Security

The module creates a default cluster security group with configurable inbound CIDR blocks. API endpoint access can be restricted to private only, public only, or both. For public access, CIDR blocks can be specified to limit which IP ranges can reach the cluster API.

### Access Management

EKS access entries provide a modern way to manage cluster access using IAM principals (users, roles). The module supports three types of access entries:

- **Admin Access**: Grant cluster admin permissions using `AmazonEKSClusterAdminPolicy`
- **GitLab Access**: Enable CI/CD pipelines to manage the cluster
- **Node Access**: Automatic EC2 instance access for joining the cluster

## Access Management

Configure admin and GitLab access by providing IAM ARNs:

```hcl
inputs = {
  admin_arn = "arn:aws:iam::123456789012:user/admin-user"
  gitlab_arn = "arn:aws:iam::123456789012:role/gitlab-ci-role"
  create_admin_access_entry = true
}
```

- Set `create_admin_access_entry = true` to create admin access entry
- Provide `admin_arn` as the IAM user or role for cluster admin
- Provide `gitlab_arn` as the IAM role for GitLab CI/CD access
- Both principals receive `AmazonEKSClusterAdminPolicy` with cluster-wide access

## OIDC Provider

The OIDC provider enables IRSA (IAM Roles for Service Accounts), allowing Kubernetes service accounts to assume IAM roles. This is automatically created when `create_oidc_provider = true`.

To use IRSA with a service account:

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: my-service-account
  namespace: default
  annotations:
    eks.amazonaws.com/role-arn: arn:aws:iam::123456789012:role/my-role
```

The OIDC provider URL is available as an output: `oidc_provider_arn`.

## EKS Pod Identity

EKS Pod Identity is a newer alternative to IRSA for granting IAM permissions to pods. Enable Pod Identity with the following configuration:

```hcl
inputs = {
  pod_identity_enabled = true
  pod_identity_namespace = "production"
  pod_identity_service_account = "my-app"
  pod_identity_policy = [
    {
      sid       = "S3Access"
      effect    = "Allow"
      actions   = ["s3:GetObject", "s3:PutObject"]
      resources = ["arn:aws:s3:::my-bucket/*"]
    }
  ]
}
```

- Enable with `pod_identity_enabled = true`
- Specify `pod_identity_namespace` and `pod_identity_service_account`
- Provide `pod_identity_policy` to define IAM permissions as a list of policy statements

The Pod Identity role ARN and name are available as outputs.

## Production Implementation Example

Below is a complete production implementation example showing how to use the EKS module in a Terragrunt-based repository.

### Terragrunt Configuration

**`terragrunt.hcl`** (EKS module):

```hcl
terraform {
  source = "git::https://git.example.com/terraform-modules/compute/eks.git?ref=v1.0.0"
}

# Include common configurations
include {
  path = find_in_parent_folders()
}

# Get VPC module outputs
dependency "vpc" {
  config_path = "../vpc"
}

# Define inputs for the EKS module
inputs = {
  project_name = "myapp"
  env          = "production"

  vpc_id     = dependency.vpc.outputs.vpc_id
  subnet_ids  = dependency.vpc.outputs.app_subnet_ids

  # Cluster configuration
  cluster_version    = "1.29"
  authentication_mode = "API"

  # API endpoint configuration
  endpoint_private_access = true
  endpoint_public_access  = true
  public_access_cidrs     = ["10.0.0.0/8", "203.0.113.0/24"]

  # Networking configuration
  service_ipv4_cidr            = "172.20.0.0/16"
  cluster_inbound_cidr_blocks    = [dependency.vpc.outputs.vpc_cidr]

  # Enable logging
  cluster_log_types = [
    "api",
    "audit",
    "authenticator",
    "controllerManager",
    "scheduler"
  ]

  # Enable zonal shift
  zonal_shift_enabled = true

  # IAM role names (optional - use defaults if not specified)
  cluster_role_name = "myapp-eks-cluster-role"
  node_role_name    = "myapp-eks-node-role"

  # Admin and GitLab access
  admin_arn                 = "arn:aws:iam::123456789012:user/myapp-admin"
  gitlab_arn                = "arn:aws:iam::123456789012:role/gitlab-myapp-prod"
  create_admin_access_entry = true

  # Enable OIDC provider for IRSA
  create_oidc_provider = true

  # Pod Identity configuration (optional)
  pod_identity_enabled     = true
  pod_identity_namespace    = "production"
  pod_identity_service_account = "app"
  pod_identity_policy = [
    {
      sid       = "S3Access"
      effect    = "Allow"
      actions   = [
        "s3:GetObject",
        "s3:PutObject",
        "s3:ListBucket"
      ]
      resources = [
        "arn:aws:s3:::myapp-production-*",
        "arn:aws:s3:::myapp-production-*/*"
      ]
    }
  ]

  # Custom security groups (optional)
  custom_security_groups = [
    {
      name        = "alb-internal-sg"
      description = "Security group for internal ALB"
      ingress = [
        {
          cidr_blocks = [dependency.vpc.outputs.vpc_cidr]
          from_port   = 443
          to_port     = 443
          protocol    = "tcp"
          description = "Allow HTTPS from VPC"
        }
      ]
      egress = [
        {
          cidr_blocks = ["0.0.0.0/0"]
          from_port   = 0
          to_port     = 0
          protocol    = "-1"
          description = "Allow all outbound"
        }
      ]
    }
  ]
}
```

### Using EKS Outputs in Other Modules

**`../rds/terragrunt.hcl`** (RDS module consuming EKS outputs):

```hcl
terraform {
  source = "git::https://git.example.com/terraform-modules/database/rds.git?ref=v1.0.0"
}

include {
  path = find_in_parent_folders()
}

dependency "vpc" {
  config_path = "../vpc"
}

dependency "eks" {
  config_path = "../eks"
}

inputs = {
  project_name = "myapp"
  env          = "production"

  vpc_id        = dependency.vpc.outputs.vpc_id
  vpc_cidr      = dependency.vpc.outputs.vpc_cidr
  subnet_ids    = dependency.vpc.outputs.db_subnet_ids

  # Allow RDS access from EKS cluster security group
  allowed_security_group_ids = [dependency.eks.outputs.cluster_security_group_id]
  allowed_cidr_blocks        = [dependency.vpc.outputs.vpc_cidr]

  # ... other RDS configuration
}
```

**`../lambda/terragrunt.hcl`** (Lambda module consuming EKS outputs):

```hcl
terraform {
  source = "git::https://git.example.com/terraform-modules/compute/lambda.git?ref=v1.0.0"
}

include {
  path = find_in_parent_folders()
}

dependency "eks" {
  config_path = "../eks"
}

inputs = {
  function_name = "myapp-processor"
  runtime       = "python3.11"
  handler       = "index.handler"

  # Environment variables for EKS interaction
  environment_variables = {
    EKS_CLUSTER_ENDPOINT = dependency.eks.outputs.cluster_endpoint
    EKS_CLUSTER_NAME   = dependency.eks.outputs.cluster_name
    EKS_CLUSTER_ARN    = dependency.eks.outputs.cluster_arn
  }

  # Grant Lambda access to EKS via security group
  vpc_id             = dependency.vpc.outputs.vpc_id
  subnet_ids         = dependency.vpc.outputs.app_subnet_ids
  allowed_security_groups = [dependency.eks.outputs.cluster_security_group_id]

  # IAM policy for kubectl access
  iam_policy_statements = [
    {
      sid       = "EKSAccess"
      effect    = "Allow"
      actions   = ["eks:DescribeCluster"]
      resources = [dependency.eks.outputs.cluster_arn]
    }
  ]
}
```

### Directory Structure

```
myapp-production/
├── terragrunt.hcl                    # Root configuration
├── vpc/
│   └── terragrunt.hcl                # VPC module configuration
├── eks/
│   └── terragrunt.hcl                # EKS module
├── rds/
│   └── terragrunt.hcl                # RDS module (consumes EKS outputs)
├── elasticache/
│   └── terragrunt.hcl                # ElastiCache module
└── lambda/
    └── terragrunt.hcl                # Lambda modules (consume EKS outputs)
```

### Initial Deployment Workflow

```bash
# Step 1: Deploy VPC first (required by EKS)
cd vpc
terragrunt init
terragrunt plan
terragrunt apply

# Step 2: Deploy EKS cluster
cd ../eks
terragrunt init
terragrunt plan
terragrunt apply

# Step 3: Configure kubectl
aws eks update-kubeconfig \
  --region ap-southeast-3 \
  --name myapp-production-cluster \
  --role-arn arn:aws:iam::123456789012:role/myapp-admin

# Step 4: Verify cluster access
kubectl get nodes
kubectl get pods --all-namespaces

# Step 5: Deploy other modules that depend on EKS
cd ..
terragrunt run-all plan
terragrunt run-all apply
```

### Upgrading Cluster Version

```bash
# Update the cluster_version in terragrunt.hcl
# cluster_version = "1.30"  # Upgrade from 1.29 to 1.30

# Preview the upgrade
teragrunt plan

# Apply the upgrade
terragrunt apply
```

Note: EKS cluster upgrades can take significant time and may cause brief application downtime during the control plane update. Always test upgrades in a staging environment first.

## Authors

- Infrastructure Team

## License

Internal use only
