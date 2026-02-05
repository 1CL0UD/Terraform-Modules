# EKS Module (Thin Wrapper)

This module is a thin wrapper around the [`terraform-aws-modules/eks`](https://registry.terraform.io/modules/terraform-aws-modules/eks/aws/latest) community module, with added support for:

- **EKS Auto Mode** - AWS-managed compute, storage, and load balancing
- **Pod Identity Associations** - Create and manage Pod Identity with optional IAM role creation
- **Custom Security Groups** - Create additional security groups alongside the cluster

## Usage

### Basic Usage (EKS Auto Mode)

```hcl
module "eks" {
  source = "path/to/terraform-modules/compute/eks"

  project_name = "myapp"
  env          = "production"
  vpc_id       = module.vpc.vpc_id
  subnet_ids   = module.vpc.private_subnet_ids

  # Access entries
  access_entries = {
    admin = {
      principal_arn = "arn:aws:iam::123456789012:role/AdminRole"
      policy_associations = {
        admin = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = { type = "cluster" }
        }
      }
    }
  }
}
```

### With Pod Identity

```hcl
module "eks" {
  source = "path/to/terraform-modules/compute/eks"

  # ... basic config ...

  pod_identity_associations = {
    app = {
      namespace       = "myapp-production"
      service_account = "app-service-account"
      create_role     = true
      role_policy = [
        {
          sid       = "S3Access"
          effect    = "Allow"
          actions   = ["s3:GetObject", "s3:PutObject"]
          resources = ["arn:aws:s3:::my-bucket/*"]
        }
      ]
    }
  }
}
```

### With Custom Security Groups

```hcl
module "eks" {
  source = "path/to/terraform-modules/compute/eks"

  # ... basic config ...

  custom_security_groups = {
    rds-access = {
      description = "Allow EKS to access RDS"
      ingress_rules = []
      egress_rules = [
        {
          from_port   = 5432
          to_port     = 5432
          protocol    = "tcp"
          cidr_blocks = ["10.0.0.0/8"]
        }
      ]
    }
  }
}
```

## Migration from Old Module

If migrating from the old `eks` module (now `eks-old`), the main differences are:

| Old Module                             | New Module                          |
| -------------------------------------- | ----------------------------------- |
| `authentication_mode`                  | Use `access_entries` instead        |
| `admin_arn`, `gitlab_arn`              | Use `access_entries` map            |
| `pod_identity_enabled` + separate vars | Use `pod_identity_associations` map |
| `custom_security_groups` (list)        | Use `custom_security_groups` (map)  |
| `security_groups`                      | Use `custom_security_groups` (map)  |

## Inputs

| Name                        | Description                      | Type           | Default  |
| --------------------------- | -------------------------------- | -------------- | -------- |
| `project_name`              | Name of the project              | `string`       | -        |
| `env`                       | Environment name                 | `string`       | -        |
| `vpc_id`                    | VPC ID for the cluster           | `string`       | -        |
| `subnet_ids`                | Subnet IDs for the cluster       | `list(string)` | -        |
| `cluster_version`           | Kubernetes version               | `string`       | `"1.34"` |
| `enable_auto_mode`          | Enable EKS Auto Mode             | `bool`         | `true`   |
| `access_entries`            | Map of access entries            | `map(object)`  | `{}`     |
| `pod_identity_associations` | Map of pod identity associations | `map(object)`  | `{}`     |
| `custom_security_groups`    | Map of custom security groups    | `map(object)`  | `{}`     |

## Outputs

| Name                                 | Description                           |
| ------------------------------------ | ------------------------------------- |
| `cluster_name`                       | Name of the EKS cluster               |
| `cluster_endpoint`                   | API server endpoint                   |
| `cluster_certificate_authority_data` | Base64 encoded CA data                |
| `cluster_security_group_id`          | Cluster security group ID             |
| `oidc_provider_arn`                  | OIDC provider ARN for IRSA            |
| `pod_identity_role_arns`             | Map of created Pod Identity role ARNs |
| `custom_security_group_ids`          | Map of custom security group IDs      |
