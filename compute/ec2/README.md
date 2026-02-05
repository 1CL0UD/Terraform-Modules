# EC2 Module

A Terraform module for creating and managing Amazon EC2 instances with comprehensive IAM roles, security groups, and storage configuration. This module provides a standardized EC2 setup with support for multiple instances, optional IAM roles for SSM and CloudWatch integration, custom security groups, and flexible EBS volume configurations. The module is designed for production use with GitLab CI/CD integration and follows AWS best practices for security and instance management.

## Resources Created

### EC2 Instance Resources

- **EC2 Instances** - Map of EC2 instances with configurable instance types, subnets, and options
- **Root Block Devices** - EBS volumes for instance root storage
- **EBS Block Devices** - Additional storage volumes attached to instances

### IAM Resources (Optional)

- **IAM Role** - IAM role for EC2 instances to access AWS services
- **IAM Instance Profile** - Instance profile that attaches the role to EC2 instances
- **IAM Policy Attachments** - Managed policies attached to the role (SSM, CloudWatch)
- **Custom IAM Policies** - Customer-managed policies created and attached
- **Inline IAM Policies** - Inline policies directly embedded in the role

### Security Group Resources

- **Security Groups** - Map of security groups with custom ingress/egress rules

## Usage

```hcl
module "ec2" {
  source = "git::https://git.example.com/terraform-modules/compute/ec2.git?ref=v1.0.0"

  project_name = "myapp"
  env          = "production"
  vpc_id       = module.vpc.vpc_id

  instances = {
    # Create multiple identical instances (web-1, web-2)
    "web" = {
      count         = 2
      ami           = "ami-1234567890abcdef0"
      instance_type = "t3.large"
      subnet_id     = module.vpc.app_subnet_ids[0]

      vpc_security_group_ids = [module.security_group.web_sg_id]

      # Load user data from a file
      user_data = file("${path.module}/scripts/install_nginx.sh")

      root_block_device = {
        volume_size = 100
        volume_type = "gp3"
        encrypted   = true
        # No kms_key_id specified, uses default AWS managed key
      }
    }

    # Create a single instance
    "bastion" = {
      ami           = "ami-1234567890abcdef0"
      instance_type = "t3.small"
      subnet_id     = module.vpc.public_subnet_ids[0]
      associate_public_ip_address = true
    }
  }

  create_iam_role = true
  iam_role_name   = "myapp-ec2-role"
}
```

## Requirements

| Name         | Version |
| ------------ | ------- |
| Terraform    | >= 1.2  |
| AWS Provider | >= 6.20 |

## Required Inputs

| Name         | Description                                    | Type     |
| ------------ | ---------------------------------------------- | -------- |
| project_name | Name of the project                            | `string` |
| env          | Environment name (e.g., production, staging)   | `string` |
| vpc_id       | VPC ID where the EC2 instances will be created | `string` |

## Optional Inputs

### EC2 Instance Configuration

| Name       | Description                              | Type                   | Default |
| ---------- | ---------------------------------------- | ---------------------- | ------- |
| instances  | Map of EC2 instances to create           | `map(object({ ... }))` | `{}`    |
| kms_key_id | KMS key ID for encryption of EBS volumes | `string`               | `null`  |

#### Instance Attributes

| Attribute                            | Description                                                  | Type           | Default  |
| ------------------------------------ | ------------------------------------------------------------ | -------------- | -------- |
| count                                | Number of identical instances to create                      | `number`       | `1`      |
| ami                                  | AMI ID for the instance                                      | `string`       | -        |
| instance_type                        | EC2 instance type (e.g., t3.large, m5.xlarge)                | `string`       | -        |
| subnet_id                            | Subnet ID where the instance will be launched                | `string`       | -        |
| associate_public_ip_address          | Associate a public IP address with the instance              | `bool`         | `false`  |
| iam_instance_profile                 | IAM instance profile name (overrides module-created profile) | `string`       | `null`   |
| vpc_security_group_ids               | List of security group IDs to attach                         | `list(string)` | `[]`     |
| user_data                            | User data script to run on instance launch                   | `string`       | `null`   |
| user_data_replace_on_change          | Replace instance when user data changes                      | `bool`         | `false`  |
| monitoring                           | Enable detailed monitoring                                   | `bool`         | `true`   |
| instance_initiated_shutdown_behavior | Shutdown behavior (stop, terminate)                          | `string`       | `"stop"` |
| disable_api_stop                     | Prevents EC2 API from stopping the instance                  | `bool`         | `false`  |
| disable_api_termination              | Prevents EC2 API from terminating the instance               | `bool`         | `false`  |

#### Block Device Configuration

| Attribute         | Description                    | Type             | Default   |
| ----------------- | ------------------------------ | ---------------- | --------- |
| root_block_device | Root EBS volume configuration  | `map(any)`       | See below |
| ebs_block_devices | List of additional EBS volumes | `list(map(any))` | `[]`      |

**root_block_device attributes:**

- `volume_type` - Volume type (gp3, gp2, io1, io2, standard). Default: `"gp3"`
- `volume_size` - Volume size in GB. Default: `100`
- `iops` - I/O operations per second (for io1/io2 or gp3). Default: `null`
- `throughput` - Throughput in MiB/s (for gp3). Default: `null`
- `delete_on_termination` - Delete volume on instance termination. Default: `true`
- `encrypted` - Encrypt volume. Default: `false`
- `kms_key_id` - KMS key ID for encryption. Default: `var.kms_key_id` or AWS managed key if null

#### Instance Metadata Options

| Attribute        | Description                                    | Type       | Default   |
| ---------------- | ---------------------------------------------- | ---------- | --------- |
| metadata_options | IMDS (Instance Metadata Service) configuration | `map(any)` | See below |

**metadata_options attributes:**

- `http_endpoint` - Enable IMDS endpoint (enabled, disabled). Default: `"enabled"`
- `http_tokens` - Require session tokens (required, optional). Default: `"optional"`
- `http_put_response_hop_limit` - Desired HTTP PUT response hop limit. Default: `1`
- `http_protocol_ipv6` - Enable IPv6 for IMDS. Default: `"disabled"`

**Note:** Set `http_tokens = "required"` to enforce IMDSv2 for enhanced security.

#### Credit Specification (T Instances)

| Attribute            | Description                     | Type       | Default   |
| -------------------- | ------------------------------- | ---------- | --------- |
| credit_specification | T instance credit configuration | `map(any)` | See below |

**credit_specification attributes:**

- `cpu_credits` - CPU credit mode (standard, unlimited). Default: `"standard"`

#### Enclave Options

| Attribute       | Description                  | Type       | Default   |
| --------------- | ---------------------------- | ---------- | --------- |
| enclave_options | Nitro Enclaves configuration | `map(any)` | See below |

**enclave_options attributes:**

- `enabled` - Enable Nitro Enclaves. Default: `false`

#### Tags and Lifecycle

| Attribute             | Description                                   | Type           | Default |
| --------------------- | --------------------------------------------- | -------------- | ------- |
| tags                  | Additional tags to apply to the instance      | `map(string)`  | `{}`    |
| ignore_changes        | List of attributes to ignore changes for      | `list(string)` | `[]`    |
| create_before_destroy | Create new instance before destroying old one | `bool`         | `false` |

### IAM Role Configuration

| Name                      | Description                                               | Type                   | Default                                                                           |
| ------------------------- | --------------------------------------------------------- | ---------------------- | --------------------------------------------------------------------------------- |
| create_iam_role           | Whether to create IAM role for EC2 instances              | `bool`                 | `false`                                                                           |
| iam_role_name             | Name for the EC2 IAM role                                 | `string`               | `"EC2SSMRole"`                                                                    |
| iam_role_description      | Description for the EC2 IAM role                          | `string`               | `"Allows EC2 instances to call AWS services like CloudWatch and Systems Manager"` |
| iam_role_path             | Path for the EC2 IAM role                                 | `string`               | `"/"`                                                                             |
| iam_instance_profile_name | Name of IAM instance profile to use (if not creating one) | `string`               | `null`                                                                            |
| iam_policy_attachments    | Map of IAM managed policy ARNs to attach                  | `map(string)`          | See below                                                                         |
| custom_iam_policies       | Map of custom IAM policies to create and attach           | `map(object({ ... }))` | `{}`                                                                              |
| inline_iam_policies       | Map of inline IAM policies to attach to the role          | `map(any)`             | `{}`                                                                              |

**Default IAM Policy Attachments:**

- `ssm` - `arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore`
- `cloudwatch_agent` - `arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy`

### Security Group Configuration

| Name            | Description                      | Type                   | Default |
| --------------- | -------------------------------- | ---------------------- | ------- |
| security_groups | Map of security groups to create | `map(object({ ... }))` | `{}`    |

#### Security Group Attributes

| Attribute          | Description                                | Type                    | Default                   |
| ------------------ | ------------------------------------------ | ----------------------- | ------------------------- |
| description        | Security group description                 | `string`                | `"${key} security group"` |
| egress_cidr_blocks | List of CIDR blocks for egress rules       | `list(string)`          | `["0.0.0.0/0"]`           |
| egress_from_port   | From port for default egress rule          | `number`                | `0`                       |
| egress_to_port     | To port for default egress rule            | `number`                | `0`                       |
| egress_protocol    | Protocol for default egress rule           | `string`                | `"-1"`                    |
| ingress_rules      | List of ingress rules                      | `list(object({ ... }))` | `[]`                      |
| tags               | Additional tags to apply to security group | `map(string)`           | `{}`                      |

**Ingress Rule Attributes:**

- `description` - Rule description. Default: `null`
- `from_port` - Start of port range. Required.
- `to_port` - End of port range. Required.
- `protocol` - Protocol (tcp, udp, icmp, -1). Required.
- `cidr_blocks` - List of CIDR blocks. Default: `null`
- `ipv6_cidr_blocks` - List of IPv6 CIDR blocks. Default: `null`
- `prefix_list_ids` - List of prefix list IDs. Default: `null`
- `security_groups` - List of security group IDs. Default: `null`
- `self` - Allow from self (same security group). Default: `false`

### Common Configuration

| Name                   | Description                                        | Type           | Default                  |
| ---------------------- | -------------------------------------------------- | -------------- | ------------------------ |
| default_tags           | Default tags to apply to all resources             | `map(string)`  | `{"Terraform" = "true"}` |
| default_ignore_changes | Default lifecycle ignore_changes for all instances | `list(string)` | `[]`                     |

## Outputs

| Name                      | Description                              |
| ------------------------- | ---------------------------------------- |
| instance_ids              | List of EC2 instance IDs                 |
| instance_arns             | List of EC2 instance ARNs                |
| instance_public_ips       | List of public IP addresses              |
| instance_private_ips      | List of private IP addresses             |
| instance_private_dns      | List of private DNS names                |
| instance_public_dns       | List of public DNS names                 |
| instances                 | Map of EC2 instances with all attributes |
| iam_role_arn              | IAM role ARN (if created)                |
| iam_role_name             | IAM role name (if created)               |
| iam_instance_profile_name | IAM instance profile name (if created)   |
| iam_instance_profile_arn  | IAM instance profile ARN (if created)    |
| security_group_ids        | List of security group IDs               |
| security_group_arns       | List of security group ARNs              |
| security_groups           | Map of security groups with attributes   |

## Architecture Notes

### Instance Management

The module creates EC2 instances using a map structure, allowing multiple instances with different configurations in a single module call. Each instance can have:

- Unique instance type, AMI, and subnet
- Separate EBS volume configurations
- Individual security group assignments
- Custom metadata options
- Instance-specific tags

### Security

- **IMDSv2**: Enable metadata security by setting `http_tokens = "required"` in metadata options
- **Encryption**: EBS volumes are encrypted by default using the provided KMS key
- **Termination Protection**: Set `disable_api_termination = true` for critical instances
- **Security Groups**: Use the integrated security group creation or reference existing groups

### EBS Optimization

EBS optimization is enabled by default for better I/O performance. Disable for instances that don't require it or to reduce costs.

### Monitoring

Detailed CloudWatch monitoring is enabled by default for enhanced observability.

### IAM Roles

When `create_iam_role = true`, the module creates an IAM role with:

- Default managed policies for SSM and CloudWatch Agent
- Support for additional custom policies
- Inline policies for specific use cases

This enables:

- Session Manager access (no need for SSH keys)
- CloudWatch metrics and logs collection
- Custom AWS service permissions

## IAM Configuration

### Default IAM Policies

When `create_iam_role = true`, the following managed policies are attached by default:

1. **AmazonSSMManagedInstanceCore** - Enables Systems Manager
2. **CloudWatchAgentServerPolicy** - Enables CloudWatch metrics and logs

### Custom IAM Policies

Create and attach custom IAM policies:

```hcl
inputs = {
  create_iam_role = true
  custom_iam_policies = {
    "s3-access" = {
      description = "Allow S3 access"
      policy = {
        Version = "2012-10-17"
        Statement = [
          {
            Action = ["s3:GetObject", "s3:PutObject"]
            Effect = "Allow"
            Resource = "arn:aws:s3:::my-bucket/*"
          }
        ]
      }
    }
  }
}
```

### Inline IAM Policies

Add inline policies directly to the role:

```hcl
inputs = {
  create_iam_role = true
  inline_iam_policies = {
    "secrets-manager" = {
      Version = "2012-10-17"
      Statement = [
        {
          Action   = "secretsmanager:GetSecretValue"
          Effect   = "Allow"
          Resource = "arn:aws:secretsmanager:ap-southeast-3:123456789012:secret:my-secret-*"
        }
      ]
    }
  }
}
```

## Security Group Configuration

### Create Custom Security Groups

```hcl
inputs = {
  security_groups = {
    "web-sg" = {
      description = "Security group for web instances"

      ingress_rules = [
        {
          from_port   = 80
          to_port     = 80
          protocol    = "tcp"
          cidr_blocks = ["0.0.0.0/0"]
          description = "Allow HTTP"
        },
        {
          from_port   = 443
          to_port     = 443
          protocol    = "tcp"
          cidr_blocks = ["0.0.0.0/0"]
          description = "Allow HTTPS"
        }
      ]
    }

    "app-sg" = {
      description = "Security group for app instances"

      ingress_rules = [
        {
          from_port       = 8080
          to_port         = 8080
          protocol        = "tcp"
          security_groups = [module.security_group.web_sg_id]
          description     = "Allow from web tier"
        }
      ]
    }
  }
}
```

### Reference Existing Security Groups

```hcl
inputs = {
  instances = {
    "web-1" = {
      ami                    = "ami-1234567890abcdef0"
      instance_type          = "t3.large"
      subnet_id              = module.vpc.app_subnet_ids[0]
      vpc_security_group_ids = [module.security_group.web_sg_id]
    }
  }
}
```

## Production Implementation Example

Below is a complete production implementation example showing how to use the EC2 module in a Terragrunt-based repository.

### Terragrunt Configuration

**`terragrunt.hcl`** (EC2 module):

```hcl
terraform {
  source = "git::https://git.example.com/terraform-modules/compute/ec2.git?ref=v1.0.0"
}

# Include common configurations
include {
  path = find_in_parent_folders()
}

# Get VPC module outputs
dependency "vpc" {
  config_path = "../vpc"
}

# Define inputs for the EC2 module
inputs = {
  project_name = "myapp"
  env          = "production"
  vpc_id       = dependency.vpc.outputs.vpc_id

  # KMS key for EBS encryption
  kms_key_id = dependency.kms.outputs.kms_key_id

  # EC2 instances configuration
  instances = {
    "web-1" = {
      ami                    = "ami-1234567890abcdef0"
      instance_type          = "t3.large"
      subnet_id              = dependency.vpc.app_subnet_ids[0]
      associate_public_ip_address = false

      # Security groups
      vpc_security_group_ids = [module.security_group.web_sg_id]

      # Root volume
      root_block_device = {
        volume_type           = "gp3"
        volume_size           = 100
        iops                  = 3000
        throughput            = 125
        delete_on_termination = true
        encrypted             = true
      }

      # Additional EBS volume for data
      ebs_block_devices = [
        {
          device_name           = "/dev/sdb"
          volume_type           = "gp3"
          volume_size           = 500
          iops                  = 5000
          throughput            = 250
          delete_on_termination = true
          encrypted             = true
        }
      ]

      # Enforce IMDSv2
      metadata_options = {
        http_endpoint               = "enabled"
        http_tokens                 = "required"
        http_put_response_hop_limit = 1
        http_protocol_ipv6          = "disabled"
      }

      # Disable termination protection for auto-scaling
      disable_api_termination = false

      # Tags
      tags = {
        Role   = "web"
        Backup = "enabled"
      }
    }

    "web-2" = {
      ami                    = "ami-1234567890abcdef0"
      instance_type          = "t3.large"
      subnet_id              = dependency.vpc.app_subnet_ids[1]
      associate_public_ip_address = false

      vpc_security_group_ids = [module.security_group.web_sg_id]

      root_block_device = {
        volume_type           = "gp3"
        volume_size           = 100
      }

      metadata_options = {
        http_tokens = "required"
      }

      tags = {
        Role   = "web"
        Backup = "enabled"
      }
    }

    "app-1" = {
      ami                    = "ami-1234567890abcdef0"
      instance_type          = "t3.xlarge"
      subnet_id              = dependency.vpc.app_subnet_ids[0]

      vpc_security_group_ids = [module.security_group.app_sg_id]

      root_block_device = {
        volume_type = "gp3"
        volume_size = 150
      }

      metadata_options = {
        http_tokens = "required"
      }

      tags = {
        Role = "application"
      }
    }
  }

  # Create IAM role with SSM and CloudWatch
  create_iam_role = true
  iam_role_name   = "myapp-production-ec2-role"

  # Add custom IAM policies
  custom_iam_policies = {
    "s3-access" = {
      description = "Allow access to application S3 buckets"
      policy = {
        Version = "2012-10-17"
        Statement = [
          {
            Effect = "Allow"
            Action = [
              "s3:GetObject",
              "s3:PutObject",
              "s3:ListBucket"
            ]
            Resource = [
              "arn:aws:s3:::myapp-production-*",
              "arn:aws:s3:::myapp-production-*/*"
            ]
          }
        ]
      }
    }
  }

  # Create security groups
  security_groups = {
    "web-sg" = {
      description = "Security group for web tier instances"

      ingress_rules = [
        {
          from_port   = 80
          to_port     = 80
          protocol    = "tcp"
          cidr_blocks = [dependency.vpc.outputs.vpc_cidr]
          description = "Allow HTTP from VPC"
        },
        {
          from_port   = 443
          to_port     = 443
          protocol    = "tcp"
          cidr_blocks = [dependency.vpc.outputs.vpc_cidr]
          description = "Allow HTTPS from VPC"
        },
        {
          from_port   = 22
          to_port     = 22
          protocol    = "tcp"
          cidr_blocks = ["10.0.0.0/8"]
          description = "Allow SSH from corporate network"
        }
      ]

      tags = {
        Tier = "web"
      }
    }

    "app-sg" = {
      description = "Security group for application tier instances"

      ingress_rules = [
        {
          from_port   = 8080
          to_port     = 8080
          protocol    = "tcp"
          self        = true
          description = "Allow inter-instance communication"
        }
      ]

      tags = {
        Tier = "application"
      }
    }
  }

  # Default tags
  default_tags = {
    Terraform   = "true"
    Environment = "production"
    ManagedBy   = "GitLab"
  }
}
```

### Using EC2 Outputs in Other Modules

**`../alb/terragrunt.hcl`** (ALB module consuming EC2 outputs):

```hcl
terraform {
  source = "git::https://git.example.com/terraform-modules/networking/alb.git?ref=v1.0.0"
}

include {
  path = find_in_parent_folders()
}

dependency "vpc" {
  config_path = "../vpc"
}

dependency "ec2" {
  config_path = "../ec2"
}

inputs = {
  project_name = "myapp"
  env          = "production"

  vpc_id     = dependency.vpc.outputs.vpc_id
  subnet_ids = dependency.vpc.public_subnet_ids

  # Target EC2 instances
  target_group_arns = {
    "web-tg" = {
      target_type = "instance"
      targets = [
        {
          id     = dependency.ec2.outputs.instances["web-1"].id
          port   = 80
        },
        {
          id     = dependency.ec2.outputs.instances["web-2"].id
          port   = 80
        }
      ]
    }
  }
}
```

### Directory Structure

```
myapp-production/
├── terragrunt.hcl                    # Root configuration
├── vpc/
│   └── terragrunt.hcl                # VPC module configuration
├── ec2/
│   └── terragrunt.hcl                # EC2 module configuration
├── alb/
│   └── terragrunt.hcl                # ALB module (consumes EC2 outputs)
└── rds/
    └── terragrunt.hcl                # RDS module configuration
```

### Initial Deployment Workflow

```bash
# Step 1: Deploy VPC first (required by EC2)
cd vpc
terragrunt init
terragrunt plan
terragrunt apply

# Step 2: Deploy EC2 instances
cd ../ec2
terragrunt init
terragrunt plan
terragrunt apply

# Step 3: Verify instance deployment
aws ec2 describe-instances \
  --filters "Name=tag:Environment,Values=production" \
  --region ap-southeast-3

# Step 4: Test SSM Session Manager access
aws ssm start-session \
  --target-id <instance-id> \
  --region ap-southeast-3

# Step 5: Deploy other modules that depend on EC2
cd ..
terragrunt run-all plan
terragrunt run-all apply
```

### Scaling with Instance Count

For multiple identical instances, use the Terragrunt `generate` block or expand the instance map:

```hcl
inputs = {
  instances = {
    for i in range(3) : "web-${i+1}" => {
      ami                    = "ami-1234567890abcdef0"
      instance_type          = "t3.large"
      subnet_id              = dependency.vpc.app_subnet_ids[i % 2]
      vpc_security_group_ids = [module.security_group.web_sg_id]
      root_block_device = {
        volume_type = "gp3"
        volume_size = 100
      }
      metadata_options = {
        http_tokens = "required"
      }
      tags = {
        Role = "web"
        Id   = i + 1
      }
    }
  }
}
```

### User Data Script Example

```hcl
inputs = {
  instances = {
    "web-1" = {
      ami           = "ami-1234567890abcdef0"
      instance_type = "t3.large"
      subnet_id     = dependency.vpc.app_subnet_ids[0]

      # User data script
      user_data = <<-EOT
        #!/bin/bash
        # Update system
        yum update -y

        # Install Nginx
        amazon-linux-extras install nginx1 -y

        # Start and enable Nginx
        systemctl start nginx
        systemctl enable nginx

        # Configure CloudWatch Agent
        /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
          -a fetch-config -m ec2 -s -c s3://my-config/config.json
      EOT

      # Replace instance when user data changes
      user_data_replace_on_change = true

      root_block_device = {
        volume_type = "gp3"
        volume_size = 100
      }
    }
  }
}
```

## Authors

- Infrastructure Team

## License

Internal use only
