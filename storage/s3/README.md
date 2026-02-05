# S3 Module (Thin Wrapper)

Thin wrapper around [`terraform-aws-modules/s3-bucket`](https://registry.terraform.io/modules/terraform-aws-modules/s3-bucket/aws/latest) for managing multiple S3 buckets.

## Features

- **Multiple buckets** from a single module call
- **Security best practices** built-in (public access blocking, encryption)
- **Optional features** available when needed:
  - Lifecycle rules
  - CORS configuration
  - Custom bucket policies
  - KMS encryption

## Usage

### Basic Usage

```hcl
module "s3" {
  source = "path/to/terraform-modules/storage/s3"

  buckets = {
    "app-assets" = {
      bucket_name       = "myapp-assets"
      versioning_status = "Enabled"
      sse_algorithm     = "AES256"
      tags = {
        Environment = "production"
      }
    }

    "logs" = {
      bucket_name       = "myapp-logs"
      versioning_status = "Enabled"
      sse_algorithm     = "AES256"
    }
  }
}
```

### With Lifecycle Rules

```hcl
buckets = {
  "archived-data" = {
    bucket_name       = "myapp-archive"
    versioning_status = "Enabled"
    sse_algorithm     = "AES256"

    lifecycle_rules = [
      {
        id     = "archive-old-versions"
        status = "Enabled"

        noncurrent_version_transitions = [
          {
            noncurrent_days = 30
            storage_class   = "GLACIER"
          }
        ]

        noncurrent_version_expiration = {
          noncurrent_days = 90
        }
      }
    ]
  }
}
```

### With Custom Policy

```hcl
buckets = {
  "shared-bucket" = {
    bucket_name       = "myapp-shared"
    versioning_status = "Enabled"
    sse_algorithm     = "AES256"

    policy = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Sid    = "AllowCrossAccount"
          Effect = "Allow"
          Principal = {
            AWS = "arn:aws:iam::123456789:role/SomeRole"
          }
          Action = ["s3:GetObject"]
          Resource = ["arn:aws:s3:::myapp-shared/*"]
        }
      ]
    })
  }
}
```

## Inputs

| Name                 | Description                 | Type          | Default |
| -------------------- | --------------------------- | ------------- | ------- |
| `buckets`            | Map of S3 buckets to create | `map(object)` | -       |
| `default_kms_key_id` | Default KMS key for SSE-KMS | `string`      | `null`  |

### Bucket Object Schema

| Field               | Description                               | Type           | Required |
| ------------------- | ----------------------------------------- | -------------- | -------- |
| `bucket_name`       | S3 bucket name                            | `string`       | Yes      |
| `versioning_status` | Enable versioning (`Enabled`/`Disabled`)  | `string`       | Yes      |
| `sse_algorithm`     | Encryption algorithm (`AES256`/`aws:kms`) | `string`       | Yes      |
| `kms_key_id`        | KMS key ID (only for `aws:kms`)           | `string`       | No       |
| `policy`            | Custom bucket policy (JSON)               | `string`       | No       |
| `force_destroy`     | Allow bucket deletion with objects        | `bool`         | `false`  |
| `lifecycle_rules`   | Lifecycle configuration rules             | `list(object)` | `[]`     |
| `cors_rule`         | CORS configuration                        | `list(object)` | `[]`     |
| `tags`              | Additional tags                           | `map(string)`  | `{}`     |

## Outputs

| Name                           | Description                  |
| ------------------------------ | ---------------------------- |
| `bucket_ids`                   | Map of bucket keys to IDs    |
| `bucket_arns`                  | Map of bucket keys to ARNs   |
| `bucket_names`                 | Map of bucket keys to names  |
| `bucket_regional_domain_names` | Map of regional domain names |
| `buckets`                      | Complete bucket details      |

## Notes

- **Security defaults**: All buckets block public access by default
- **Terraform tag**: Automatically added to match provider `default_tags`
- **Ownership**: Set to `BucketOwnerEnforced` for simplicity
- **Community module**: Version pinned at `4.2.2` - update as needed
