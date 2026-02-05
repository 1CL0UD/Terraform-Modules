########################################
# Mandatory SSM Role
########################################

locals {
  ssm_role_name = var.ssm_role_name != null ? var.ssm_role_name : "${var.project_name}-${var.env}-ssm-role"
}

resource "aws_iam_role" "ssm" {
  name        = local.ssm_role_name
  description = "Mandatory SSM role for ${var.project_name}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })

  tags = var.default_tags
}

resource "aws_iam_instance_profile" "ssm" {
  name  = local.ssm_role_name
  role  = aws_iam_role.ssm.name
}

resource "aws_iam_role_policy_attachment" "ssm_standard" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore",
    "arn:aws:iam::aws:policy/AmazonSSMManagedEC2InstanceDefaultPolicy"
  ])

  role       = aws_iam_role.ssm.name
  policy_arn = each.value
}

# The policy you mentioned is always created
resource "aws_iam_policy" "ssm_logs" {
  name        = "${var.project_name}-${var.env}-ssm-logs-policy"
  description = "Allow S3 access for SSM logging"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = ["s3:GetBucketLocation", "s3:GetEncryptionConfiguration"]
        Resource = ["arn:aws:s3:::imigrasi-ssm-bucket"]
      },
      {
        Effect = "Allow"
        Action = ["s3:PutObject", "s3:PutObjectAcl", "s3:GetObject"]
        Resource = ["arn:aws:s3:::imigrasi-ssm-bucket/production/${data.aws_caller_identity.current.account_id}/*"]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_logs" {
  role       = aws_iam_role.ssm.name
  policy_arn = aws_iam_policy.ssm_logs.arn
}

########################################
# Custom Project Roles
########################################

resource "aws_iam_role" "custom" {
  for_each = var.iam_roles

  name        = each.key
  description = try(each.value.description, "Custom role ${each.key}")

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })

  tags = var.default_tags
}

resource "aws_iam_instance_profile" "custom" {
  for_each = var.iam_roles
  name     = each.key
  role     = aws_iam_role.custom[each.key].name
}

# Standard attachments for custom roles
resource "aws_iam_role_policy_attachment" "custom_managed" {
  for_each = {
    for pair in flatten([
      for role_key, role_config in var.iam_roles : [
        for policy_arn in try(role_config.policy_arns, []) : {
          role_key   = role_key
          policy_arn = policy_arn
        }
      ]
    ]) : "${pair.role_key}-${pair.policy_arn}" => pair
  }

  role       = aws_iam_role.custom[each.value.role_key].name
  policy_arn = each.value.policy_arn
}

# Baseline SSM logging for custom roles (matching your standard)
resource "aws_iam_role_policy_attachment" "custom_ssm_baseline" {
  for_each   = var.iam_roles
  role       = aws_iam_role.custom[each.key].name
  policy_arn = aws_iam_policy.ssm_logs.arn
}

# AWS managed SSM policies for custom roles (enables SSM access)
resource "aws_iam_role_policy_attachment" "custom_ssm_managed" {
  for_each = {
    for pair in flatten([
      for role_key in keys(var.iam_roles) : [
        for policy_arn in [
          "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore",
          "arn:aws:iam::aws:policy/AmazonSSMManagedEC2InstanceDefaultPolicy"
        ] : {
          role_key   = role_key
          policy_arn = policy_arn
        }
      ]
    ]) : "${pair.role_key}-${pair.policy_arn}" => pair
  }

  role       = aws_iam_role.custom[each.value.role_key].name
  policy_arn = each.value.policy_arn
}

# Inline and Custom Policies for custom roles
resource "aws_iam_policy" "custom" {
  for_each = {
    for pair in flatten([
      for role_key, role_config in var.iam_roles : [
        for policy_key, policy_doc in try(role_config.custom_iam_policies, {}) : {
          role_key   = role_key
          policy_key = policy_key
          policy     = policy_doc
        }
      ]
    ]) : "${pair.role_key}-${pair.policy_key}" => pair
  }

  name   = "${each.value.role_key}-${each.value.policy_key}"
  policy = jsonencode(each.value.policy)
}

resource "aws_iam_role_policy_attachment" "custom_logic" {
  for_each = {
    for pair in flatten([
      for role_key, role_config in var.iam_roles : [
        for policy_key, policy_doc in try(role_config.custom_iam_policies, {}) : {
          role_key   = role_key
          policy_key = policy_key
        }
      ]
    ]) : "${pair.role_key}-${pair.policy_key}" => pair
  }

  role       = aws_iam_role.custom[each.value.role_key].name
  policy_arn = aws_iam_policy.custom[each.key].arn
}

data "aws_caller_identity" "current" {}
