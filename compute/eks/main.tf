################################################################################
# EKS Cluster (using terraform-aws-modules/eks)
################################################################################

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  cluster_name    = "${var.project_name}-${var.env}-cluster"
  cluster_version = var.cluster_version

  # Networking
  vpc_id     = var.vpc_id
  subnet_ids = var.subnet_ids

  # Endpoints
  cluster_endpoint_public_access       = var.cluster_endpoint_public_access
  cluster_endpoint_private_access      = var.cluster_endpoint_private_access
  cluster_endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs

  # Logging
  cluster_enabled_log_types = var.cluster_enabled_log_types

  # EKS Auto Mode
  compute_config = var.enable_auto_mode ? {
    enabled       = true
    node_pools    = var.auto_mode_node_pools
    node_role_arn = null
  } : null

  storage_config = var.enable_auto_mode ? {
    block_storage = {
      enabled = true
    }
  } : null

  # Auto Mode IAM resources
  create_auto_mode_iam_resources = var.enable_auto_mode

  # Access
  enable_cluster_creator_admin_permissions = var.enable_cluster_creator_admin_permissions
  access_entries                           = var.access_entries

  # Security Groups
  cluster_security_group_additional_rules = var.cluster_security_group_additional_rules

  # Attach custom security groups to cluster
  cluster_additional_security_group_ids = [
    for k, v in aws_security_group.custom : v.id
  ]

  tags = merge(
    {
      Name        = "${var.project_name}-${var.env}-cluster"
      Environment = var.env
      Project     = var.project_name
    },
    var.tags
  )
}

################################################################################
# Pod Identity Associations
################################################################################

resource "aws_iam_role" "pod_identity" {
  for_each = { for k, v in var.pod_identity_associations : k => v if v.create_role }

  name = "${var.project_name}-${var.env}-${each.key}-pod-identity"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowEksAuthToAssumeRoleForPodIdentity"
        Effect = "Allow"
        Principal = {
          Service = "pods.eks.amazonaws.com"
        }
        Action = [
          "sts:AssumeRole",
          "sts:TagSession",
        ]
      }
    ]
  })

  tags = merge(
    {
      Name        = "${var.project_name}-${var.env}-${each.key}-pod-identity"
      Environment = var.env
      Component   = "pod-identity"
    },
    var.tags
  )
}

data "aws_iam_policy_document" "pod_identity" {
  for_each = { for k, v in var.pod_identity_associations : k => v if v.create_role && length(v.role_policy) > 0 }

  dynamic "statement" {
    for_each = each.value.role_policy
    content {
      sid       = statement.value.sid
      effect    = statement.value.effect
      actions   = statement.value.actions
      resources = statement.value.resources
    }
  }
}

resource "aws_iam_policy" "pod_identity" {
  for_each = { for k, v in var.pod_identity_associations : k => v if v.create_role && length(v.role_policy) > 0 }

  name   = "${var.project_name}-${var.env}-${each.key}-pod-identity-policy"
  policy = data.aws_iam_policy_document.pod_identity[each.key].json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "pod_identity_custom" {
  for_each = { for k, v in var.pod_identity_associations : k => v if v.create_role && length(v.role_policy) > 0 }

  role       = aws_iam_role.pod_identity[each.key].name
  policy_arn = aws_iam_policy.pod_identity[each.key].arn
}

resource "aws_iam_role_policy_attachment" "pod_identity_managed" {
  for_each = merge([
    for k, v in var.pod_identity_associations : {
      for idx, arn in v.role_policy_arns : "${k}-${idx}" => {
        role_key   = k
        policy_arn = arn
      }
    } if v.create_role
  ]...)

  role       = aws_iam_role.pod_identity[each.value.role_key].name
  policy_arn = each.value.policy_arn
}

resource "aws_eks_pod_identity_association" "this" {
  for_each = var.pod_identity_associations

  cluster_name    = module.eks.cluster_name
  namespace       = each.value.namespace
  service_account = each.value.service_account
  role_arn        = each.value.create_role ? aws_iam_role.pod_identity[each.key].arn : each.value.role_arn

  tags = var.tags
}
