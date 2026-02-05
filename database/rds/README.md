# RDS Module

A Terraform module for creating Amazon RDS database instances with optional read replicas and RDS Proxy. This module provides a standardized RDS setup for PostgreSQL, MySQL, and Aurora engines with comprehensive security, monitoring, and configuration options.

## Resources Created

### Database Resources

- **RDS Instance** - Primary database instance with gp3 storage and encryption
- **Read Replica** (optional) - Read replica for read scaling
- **DB Subnet Group** - Subnet group for database deployment
- **DB Parameter Group** - Custom parameter group with customizable parameters

### RDS Proxy (optional)

- **RDS Proxy** - Database proxy with connection pooling
- **RDS Proxy Target Group** - Default target group configuration
- **RDS Proxy Target** - Association with the primary database instance

### Security

- **RDS Security Group** - Security group for database instances
- **RDS Proxy Security Group** - Security group for RDS proxy
- Configurable ingress rules from CIDR blocks and security groups

### IAM & Secrets

- **RDS Monitoring Role** - IAM role for enhanced monitoring
- **RDS Proxy Role** - IAM role for proxy Secrets Manager access
- **RDS Proxy Policy** - Custom policy for Secrets Manager and KMS access
- **Secrets Manager Secret** - Secret configuration for database credentials

## Usage

```hcl
module "rds" {
  source = "git::https://git.example.com/terraform-modules/database/rds.git?ref=v1.0.0"

  project_name = "myapp"
  env          = "production"

  vpc_id        = module.vpc.vpc_id
  vpc_cidr      = module.vpc.vpc_cidr
  subnet_ids    = module.vpc.db_subnet_ids
  account_id    = data.aws_caller_identity.current.account_id
  kms_key_id    = "arn:aws:kms:ap-southeast-3:123456789012:key/xxxx-xxxx"

  identifier            = "myapp-db-production"
  engine                = "postgres"
  engine_version        = "16.9"
  instance_class        = "db.t4g.xlarge"
  allocated_storage     = 100
  max_allocated_storage = 1000

  allowed_cidr_blocks = [module.vpc.vpc_cidr]

  create_rds_proxy = true
}
```

## Requirements

| Name         | Version |
| ------------ | ------- |
| Terraform    | >= 1.0  |
| AWS Provider | >= 5.0  |

## Required Inputs

| Name         | Description                                  | Type           |
| ------------ | -------------------------------------------- | -------------- |
| project_name | Name of the project                          | `string`       |
| env          | Environment name (e.g., production, staging) | `string`       |
| account_id   | AWS Account ID                               | `string`       |
| vpc_id       | VPC ID where RDS will be deployed            | `string`       |
| vpc_cidr     | VPC CIDR block for security group ingress    | `string`       |
| subnet_ids   | List of subnet IDs for the RDS subnet group  | `list(string)` |
| kms_key_id   | KMS Key ID for RDS encryption                | `string`       |

## Optional Inputs

| Name                                  | Description                                                               | Type                                          | Default                    |
| ------------------------------------- | ------------------------------------------------------------------------- | --------------------------------------------- | -------------------------- |
| identifier                            | Database identifier                                                       | `string`                                      | `null`                     |
| engine                                | Database engine (postgres, mysql, aurora-postgresql, aurora-mysql)        | `string`                                      | `"postgres"`               |
| engine_version                        | Database engine version                                                   | `string`                                      | `"16.9"`                   |
| instance_class                        | Database instance class                                                   | `string`                                      | `"db.t4g.xlarge"`          |
| allocated_storage                     | Initial allocated storage in GB                                           | `number`                                      | `100`                      |
| max_allocated_storage                 | Maximum allocated storage for auto-scaling in GB                          | `number`                                      | `1000`                     |
| enable_storage_autoscaling            | Enable storage auto-scaling                                               | `bool`                                        | `true`                     |
| storage_type                          | Storage type (gp2, gp3, io1, io2)                                         | `string`                                      | `"gp3"`                    |
| iops                                  | IOPS for gp3/io1/io2 storage                                              | `number`                                      | `3000`                     |
| storage_throughput                    | Storage throughput for gp3 in MB/s                                        | `number`                                      | `125`                      |
| username                              | Database master username                                                  | `string`                                      | `"postgres"`               |
| port                                  | Database port                                                             | `number`                                      | `5432`                     |
| multi_az                              | Enable Multi-AZ deployment                                                | `bool`                                        | `false`                    |
| backup_retention_period               | Backup retention period in days (0-35)                                    | `number`                                      | `7`                        |
| monitoring_interval                   | Enhanced monitoring interval in seconds (0, 1, 5, 10, 15, 30, 60)         | `number`                                      | `60`                       |
| performance_insights_enabled          | Enable Performance Insights                                               | `bool`                                        | `true`                     |
| performance_insights_retention_period | Performance Insights retention period in days (7, 731)                    | `number`                                      | `7`                        |
| deletion_protection                   | Enable deletion protection                                                | `bool`                                        | `true`                     |
| skip_final_snapshot                   | Skip final snapshot on deletion                                           | `bool`                                        | `false`                    |
| create_read_replica                   | Create a read replica                                                     | `bool`                                        | `false`                    |
| read_replica_instance_class           | Read replica instance class                                               | `string`                                      | `"db.t4g.medium"`          |
| create_rds_proxy                      | Create RDS Proxy                                                          | `bool`                                        | `true`                     |
| proxy_engine_family                   | RDS Proxy engine family (POSTGRESQL, MYSQL)                               | `string`                                      | `"POSTGRESQL"`             |
| proxy_debug_logging                   | Enable RDS Proxy debug logging                                            | `bool`                                        | `false`                    |
| proxy_idle_client_timeout             | RDS Proxy idle client timeout in seconds                                  | `number`                                      | `1800`                     |
| proxy_require_tls                     | Require TLS for RDS Proxy connections                                     | `bool`                                        | `false`                    |
| proxy_client_password_auth_type       | Client password auth type (POSTGRES_SCRAM_SHA_256, MYSQL_NATIVE_PASSWORD) | `string`                                      | `"POSTGRES_SCRAM_SHA_256"` |
| proxy_iam_auth_enabled                | Enable IAM authentication for RDS Proxy                                   | `bool`                                        | `false`                    |
| proxy_connection_borrow_timeout       | RDS Proxy connection borrow timeout in seconds                            | `number`                                      | `120`                      |
| proxy_max_connections_percent         | RDS Proxy max connections percent                                         | `number`                                      | `100`                      |
| proxy_max_idle_connections_percent    | RDS Proxy max idle connections percent                                    | `number`                                      | `50`                       |
| proxy_session_pinning_filters         | RDS Proxy session pinning filters                                         | `list(string)`                                | `[]`                       |
| allowed_cidr_blocks                   | List of CIDR blocks allowed to access RDS                                 | `list(string)`                                | `[]`                       |
| allowed_security_group_ids            | List of security group IDs allowed to access RDS                          | `list(string)`                                | `[]`                       |
| custom_parameters                     | Custom parameter group parameters                                         | `list(object({ name, value, apply_method }))` | `[]`                       |

## Outputs

| Name                        | Description                                  |
| --------------------------- | -------------------------------------------- |
| db_instance_id              | The RDS instance identifier                  |
| db_instance_endpoint        | The RDS instance endpoint                    |
| db_instance_arn             | The RDS instance ARN                         |
| db_instance_port            | The RDS instance port                        |
| db_instance_address         | The RDS instance address                     |
| db_instance_username        | The RDS instance master username (sensitive) |
| db_subnet_group_name        | The DB subnet group name                     |
| db_subnet_group_arn         | The DB subnet group ARN                      |
| db_parameter_group_name     | The DB parameter group name                  |
| db_parameter_group_arn      | The DB parameter group ARN                   |
| db_security_group_id        | The RDS security group ID                    |
| read_replica_id             | The read replica identifier (if created)     |
| read_replica_endpoint       | The read replica endpoint (if created)       |
| read_replica_arn            | The read replica ARN (if created)            |
| rds_proxy_id                | The RDS proxy identifier (if created)        |
| rds_proxy_endpoint          | The RDS proxy endpoint (if created)          |
| rds_proxy_arn               | The RDS proxy ARN (if created)               |
| rds_proxy_security_group_id | The RDS proxy security group ID (if created) |
| rds_secret_arn              | The RDS secret ARN                           |
| rds_secret_name             | The RDS secret name                          |
| rds_monitoring_role_arn     | The RDS monitoring role ARN                  |
| rds_monitoring_role_name    | The RDS monitoring role name                 |
| rds_proxy_role_arn          | The RDS proxy role ARN (if created)          |
| rds_proxy_role_name         | The RDS proxy role name (if created)         |

## Architecture Notes

### Storage Configuration

- Default gp3 storage with 3000 IOPS and 125 MB/s throughput
- Storage auto-scaling enabled by default
- Encryption enabled with provided KMS key

### Security

- Security groups with configurable ingress rules
- Support for CIDR blocks and security group references
- Separate security groups for RDS instance and RDS proxy
- All traffic encrypted with KMS

### Monitoring

- Enhanced monitoring with 60-second interval
- Performance Insights enabled by default
- CloudWatch logs exported (postgresql, upgrade)

### RDS Proxy

- SECRETS authentication scheme
- Connection pooling with configurable settings
- TLS support (optional)
- IAM authentication support (optional)

### Secrets Management

- Secret configuration created in Terraform
- Actual credentials managed externally (AWS Console, CLI, etc.)
- Secret structure follows AWS RDS format

### High Availability

- Read replica support (optional)
- Multi-AZ support (optional)
- Automatic failover with Multi-AZ

## Secrets Management

The module creates a Secrets Manager secret but does NOT store the actual secret value in Terraform. The credentials should be managed externally:

```bash
# Set the secret value using AWS CLI
aws secretsmanager put-secret-value \
  --secret-id production/rds/myapp \
  --secret-string '{
    "username": "postgres",
    "password": "your_secure_password_here",
    "host": "myapp-db-production.xxxxx.rds.amazonaws.com",
    "port": 5432,
    "dbname": "postgres",
    "engine": "postgres"
  }'
```

## Custom Parameters

You can customize the parameter group with custom parameters:

```hcl
custom_parameters = [
  {
    name         = "shared_buffers"
    value        = "256MB"
    apply_method = "pending-reboot"
  },
  {
    name         = "max_connections"
    value        = "200"
    apply_method = "pending-reboot"
  }
]
```

## Authors

- Infrastructure Team

## License

Internal use only

---

## Production Implementation Example

Below is a complete production implementation example showing how to use the RDS module in a Terragrunt-based repository.

### Terragrunt Configuration

**`terragrunt.hcl`** (RDS module):

```hcl
terraform {
  source = "git::https://git.example.com/terraform-modules/database/rds.git?ref=v1.0.0"
}

# Include common configurations
include {
  path = find_in_parent_folders()
}

# Get VPC module outputs
dependency "vpc" {
  config_path = "../vpc"
}

# Define inputs for the RDS module
inputs = {
  project_name = "myapp"
  env          = "production"

  vpc_id        = dependency.vpc.outputs.vpc_id
  vpc_cidr      = dependency.vpc.outputs.vpc_cidr
  subnet_ids    = dependency.vpc.outputs.db_subnet_ids
  account_id    = "123456789012"
  kms_key_id    = "arn:aws:kms:ap-southeast-3:123456789012:key/b033f622-edd7-4c6c-b51d-ae135131c394"

  identifier            = "myapp-db-production"
  engine                = "postgres"
  engine_version        = "16.9"
  instance_class        = "db.t4g.xlarge"
  allocated_storage     = 2000
  max_allocated_storage = 3000
  storage_type          = "gp3"
  iops                  = 12000
  storage_throughput    = 500

  username               = "myappdb"
  port                   = 5432
  multi_az               = false
  backup_retention_period = 7

  monitoring_interval                   = 60
  performance_insights_enabled          = true
  performance_insights_retention_period = 465

  deletion_protection  = true
  skip_final_snapshot  = false

  create_read_replica       = true
  read_replica_instance_class = "db.t4g.small"

  create_rds_proxy              = true
  proxy_engine_family          = "POSTGRESQL"
  proxy_client_password_auth_type = "POSTGRES_SCRAM_SHA_256"
  proxy_idle_client_timeout    = 1800
  proxy_require_tls            = false

  # Allow access from EKS security group
  allowed_security_group_ids = [dependency.eks.outputs.cluster_security_group_id]
  allowed_cidr_blocks        = [dependency.vpc.outputs.vpc_cidr]

  # Custom PostgreSQL parameters for performance tuning
  custom_parameters = [
    {
      name         = "shared_buffers"
      value        = "33554432"
      apply_method = "pending-reboot"
    },
    {
      name         = "max_worker_processes"
      value        = "56"
      apply_method = "pending-reboot"
    },
    {
      name         = "max_parallel_workers"
      value        = "48"
      apply_method = "immediate"
    }
  ]
}
```

**`../terragrunt.hcl`** (parent, for GitLab state backend):

```hcl
# GitLab HTTP backend configuration
remote_state {
  backend = "http"

  config = {
    address        = "https://git.example.com/api/v4/projects/${get_env("GITLAB_PROJECT_ID")}/terraform/state/myapp-rds"
    lock_address   = "https://git.example.com/api/v4/projects/${get_env("GITLAB_PROJECT_ID")}/terraform/state/myapp-rds/lock"
    unlock_address = "https://git.example.com/api/v4/projects/${get_env("GITLAB_PROJECT_ID")}/terraform/state/myapp-rds/lock"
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

### Using RDS Outputs in Other Modules

**`../eks/terragrunt.hcl`** (EKS module consuming RDS outputs):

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

# Get RDS module outputs
dependency "rds" {
  config_path = "../rds"
}

inputs = {
  vpc_id            = dependency.vpc.outputs.vpc_id
  subnet_ids        = dependency.vpc.outputs.app_subnet_ids
  cluster_name      = "myapp-production"
  cluster_version   = "1.29"

  # Add RDS connection details to Kubernetes secrets
  rds_endpoint      = dependency.rds.outputs.rds_proxy_enabled ? dependency.rds.outputs.rds_proxy_endpoint : dependency.rds.outputs.db_instance_endpoint
  rds_port          = dependency.rds.outputs.db_instance_port
  rds_secret_arn    = dependency.rds.outputs.rds_secret_arn
  rds_security_group_id = dependency.rds.outputs.db_security_group_id
}
```

**`../lambda/terragrunt.hcl`** (Lambda module consuming RDS outputs):

```hcl
terraform {
  source = "git::https://git.example.com/terraform-modules/compute/lambda.git?ref=v1.0.0"
}

include {
  path = find_in_parent_folders()
}

# Get RDS module outputs
dependency "rds" {
  config_path = "../rds"
}

inputs = {
  function_name  = "myapp-data-processor"
  runtime        = "python3.11"
  handler        = "index.handler"

  # Environment variables for RDS connection
  environment_variables = {
    DB_ENDPOINT = dependency.rds.outputs.rds_proxy_enabled ? dependency.rds.outputs.rds_proxy_endpoint : dependency.rds.outputs.db_instance_endpoint
    DB_PORT     = dependency.rds.outputs.db_instance_port
    DB_NAME     = "myappdb"
    DB_SECRET_ARN = dependency.rds.outputs.rds_secret_arn
  }

  # Grant Lambda access to RDS via security group
  vpc_id            = dependency.vpc.outputs.vpc_id
  subnet_ids        = dependency.vpc.outputs.app_subnet_ids
  allowed_security_groups = [dependency.rds.outputs.db_security_group_id]
}
```

### Directory Structure

```
myapp-production/
├── terragrunt.hcl                    # Root configuration
├── vpc/
│   └── terragrunt.hcl                # VPC module configuration
├── rds/
│   └── terragrunt.hcl                # RDS module configuration
├── eks/
│   └── terragrunt.hcl                # EKS module (consumes RDS outputs)
├── lambda/
│   └── terragrunt.hcl                # Lambda modules (consume RDS outputs)
└── elasticache/
    └── terragrunt.hcl                # ElastiCache module
```

### Initial Deployment Workflow

```bash
# Step 1: Deploy VPC first (required by RDS)
cd vpc
terragrunt init
terragrunt plan
terragrunt apply

# Step 2: Deploy RDS
cd ../rds
terragrunt init
terragrunt plan
terragrunt apply

# Step 3: Set the RDS secret value
aws secretsmanager put-secret-value \
  --secret-id production/rds/myapp \
  --secret-string '{
    "username": "myappdb",
    "password": "your_secure_password_here",
    "host": "myapp-db-production.xxxxx.ap-southeast-3.rds.amazonaws.com",
    "port": 5432,
    "dbname": "myappdb",
    "engine": "postgres"
  }'

# Step 4: Deploy other modules that depend on RDS
cd ..
terragrunt run-all plan
terragrunt run-all apply
```

### Migration from Existing RDS

If migrating an existing RDS instance to Terraform management:

```bash
# Step 1: Import the existing RDS instance
cd rds
terraform import aws_db_instance.main myapp-db-production

# Step 2: Import the subnet group
terraform import aws_db_subnet_group.main myapp-production-subnet-group

# Step 3: Import the parameter group
terraform import aws_db_parameter_group.main myapp-production-postgres-16

# Step 4: Import the security group
terraform import aws_security_group.rds sg-xxxxxxxx

# Step 5: Import the secret
terraform import aws_secretsmanager_secret.proxy production/rds/myapp

# Step 6: Run plan to verify no changes
terragrunt plan

# Step 7: Apply if plan shows no changes or desired updates
terragrunt apply
```

### Upgrading RDS Version

```bash
# Update the engine_version in terragrunt.hcl
# engine_version = "17.2"  # Upgrade from 16.9 to 17.2

# Preview the upgrade
terragrunt plan

# Apply the upgrade
terragrunt apply
```

Note: RDS version upgrades can take significant time and may require application downtime. Always test in a staging environment first.
