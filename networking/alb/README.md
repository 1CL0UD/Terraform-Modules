# Application Load Balancer Module

This module creates an Application Load Balancer with configurable listeners, rules, and target groups.

## Features

- Creates an internal Application Load Balancer
- Configurable HTTP and HTTPS listeners
- Flexible routing rules with host header and path pattern conditions
- Target group management with health checks
- Support for URL and host header rewriting transforms

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| aws | >= 5.0 |

## Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| project\_name | Name of the project | `string` | n/a | yes |
| env | Environment name | `string` | n/a | yes |
| vpc\_id | VPC ID where the ALB will be deployed | `string` | n/a | yes |
| subnet\_ids | List of subnet IDs for the ALB | `list(string)` | n/a | yes |
| security\_group\_ids | List of security group IDs for the ALB | `list(string)` | n/a | yes |
| certificate\_arn | Default ARN of the ACM certificate for HTTPS listeners | `string` | `null` | no |
| default\_tags | Default tags to apply to all resources | `map(string)` | `{}` | no |
| idle\_timeout | Idle timeout for the ALB in seconds | `number` | `60` | no |
| access\_logs\_enabled | Enable access logs for the ALB | `bool` | `false` | no |
| access\_logs\_bucket | S3 bucket name for storing access logs | `string` | `null` | no |
| access\_logs\_prefix | Prefix for access log objects in S3 bucket | `string` | `null` | no |
| target\_groups | Map of target group configurations | `map(object({...}))` | `{}` | no |
| target\_group\_attachments | Map of target group attachments | `map(list(string))` | `{}` | no |
| listeners | Map of listener configurations | `map(object({...}))` | `{"http":{"port":80,"protocol":"HTTP"},"https":{"port":443,"protocol":"HTTPS"}}` | no |
| rules | Map of listener rules | `map(object({...}))` | `{}` | no |
| transforms | Transforms to apply to listener rules | `map(object({...}))` | `{}` | no |

## Usage

```hcl
module "alb" {
  source = "./networking/alb"

  project_name       = "my-project"
  env               = "prod"
  vpc_id            = "vpc-12345678"
  subnet_ids        = ["subnet-12345678", "subnet-87654321"]
  security_group_ids = ["sg-12345678"]

  target_groups = {
    app = {
      port = 8080
      path = "/health"
    }
  }

  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"
      default_action = {
        type         = "fixed-response"
        content_type = "text/plain"
        message_body = "Default response"
        status_code  = "200"
      }
    },
    https = {
      port            = 443
      protocol        = "HTTPS"
      certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/abc123"
      default_action = {
        type           = "forward"
        target_group_key = "app"
      }
    }
  }

  rules = {
    api_rule = {
      listener_key     = "https"
      priority         = 100
      target_group_key = "app"
      path_patterns    = ["/api/*"]
    }
  }

  # Optional: URL and Host Header Rewriting Transforms
  transforms = {
    api_rule = {
      type = "url-rewrite"
      url_rewrite_config = {
        rewrite = {
          regex   = "^/api/v1(/.*)?$"
          replace = "$1"
        }
      }
    }
  }
}
```

## Transforms

The module supports URL and host header rewriting transforms using the `transforms` variable. Each transform corresponds to a rule by using the same key.

### Transform Configuration

```hcl
transforms = {
  rule_key = {
    type = string                    # "url-rewrite" or "host-header-rewrite"
    url_rewrite_config = optional(object({    # Only for url-rewrite type
      rewrite = object({
        regex   = string
        replace = string
      })
    }))
    host_header_rewrite_config = optional(object({  # Only for host-header-rewrite type
      rewrite = object({
        regex   = string
        replace = string
      })
    }))
  }
}
```

### Example: Path Stripping for Ollama

To strip the `/ollama` prefix from incoming requests (e.g., transform `/ollama/api/chat` to `/api/chat`):

```hcl
rules = {
  "https-ollama" = {
    listener_key     = "https"
    priority         = 100
    target_group_key = "ollama"
    path_patterns    = ["/ollama/*"]
  }
}

transforms = {
  "https-ollama" = {
    type = "url-rewrite"
    url_rewrite_config = {
      rewrite = {
        regex   = "^/ollama(/.*)?$"
        replace = "$1"
      }
    }
  }
}
```

This configuration will:
1. Match requests with paths starting with `/ollama/*`
2. Rewrite the path by removing the `/ollama` prefix
3. Forward the transformed request to the target group

## Access Logs

The module supports enabling access logs for the ALB. To enable access logs, set the following variables:

- `access_logs_enabled`: Set to `true` to enable access logs
- `access_logs_bucket`: S3 bucket name where logs will be stored
- `access_logs_prefix`: Optional prefix for log objects in the S3 bucket

### Example: Enabling Access Logs

#### Terraform Usage

```hcl
module "alb" {
  source = "./networking/alb"

  project_name       = "my-project"
  env               = "prod"
  vpc_id            = "vpc-12345678"
  subnet_ids        = ["subnet-12345678", "subnet-87654321"]
  security_group_ids = ["sg-12345678"]

  # Enable access logs
  access_logs_enabled = true
  access_logs_bucket  = "my-access-logs-bucket"
  access_logs_prefix  = "alb-logs"

  # ... rest of configuration
}
```

#### Terragrunt Usage

```hcl
module "alb" {
  source = "../../../networking/alb"  # Adjust path as needed

  project_name       = "my-project"
  env               = "prod"
  vpc_id            = "vpc-12345678"
  subnet_ids        = ["subnet-12345678", "subnet-87654321"]
  security_group_ids = ["sg-12345678"]

  # Enable access logs
  access_logs_enabled = true
  access_logs_bucket  = "my-access-logs-bucket"
  access_logs_prefix  = "alb-logs"

  # ... rest of configuration
}
```

Alternatively, if using terragrunt.hcl:

```hcl
include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../networking/alb"
}

inputs = {
  project_name       = "my-project"
  env               = "prod"
  vpc_id            = "vpc-12345678"
  subnet_ids        = ["subnet-12345678", "subnet-87654321"]
  security_group_ids = ["sg-12345678"]

  # Enable access logs
  access_logs_enabled = true
  access_logs_bucket  = "my-access-logs-bucket"
  access_logs_prefix  = "alb-logs"

  # ... rest of configuration
}
```

> Note: The S3 bucket must exist and have appropriate policies to receive ALB access logs.

## Outputs

| Name | Description |
|------|-------------|
| alb\_arn | ARN of the ALB |
| alb\_dns\_name | DNS name of the ALB |
| alb\_zone\_id | Zone ID of the ALB |
| target\_group\_arns | Map of target group names to ARNs |
| listeners | Map of listener keys to ARNs |