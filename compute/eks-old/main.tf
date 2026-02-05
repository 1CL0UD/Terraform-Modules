# EKS Cluster
resource "aws_eks_cluster" "main" {
  name = "${var.project_name}-${var.env}-cluster"

  access_config {
    authentication_mode = var.authentication_mode
  }

  role_arn = aws_iam_role.cluster.arn
  version  = var.cluster_version

  bootstrap_self_managed_addons = false

  compute_config {
    enabled       = true
    node_pools    = []
    node_role_arn = ""
  }

  kubernetes_network_config {
    elastic_load_balancing {
      enabled = true
    }
    ip_family         = "ipv4"
    service_ipv4_cidr = var.service_ipv4_cidr
  }

  storage_config {
    block_storage {
      enabled = true
    }
  }

  vpc_config {
    endpoint_private_access = var.endpoint_private_access
    endpoint_public_access  = var.endpoint_public_access
    public_access_cidrs     = var.public_access_cidrs
    subnet_ids              = var.subnet_ids
    security_group_ids      = concat(
      var.cluster_security_group_ids != null ? var.cluster_security_group_ids : [],
      [for name in var.security_group_names : aws_security_group.this[name].id]
    )
  }

  upgrade_policy {
    support_type = "STANDARD"
  }

  zonal_shift_config {
    enabled = var.zonal_shift_enabled
  }

  enabled_cluster_log_types = var.cluster_log_types

  tags = {
    Name = "${var.project_name}-${var.env}-cluster"
  }

  # Ensure that IAM Role permissions are created before and deleted
  # after EKS Cluster handling. Otherwise, EKS will not be able to
  # properly delete EKS managed EC2 infrastructure such as Security Groups.
  depends_on = [
    aws_iam_role_policy_attachment.cluster_AmazonEKSClusterPolicy,
    aws_iam_role_policy_attachment.cluster_AmazonEKSComputePolicy,
    aws_iam_role_policy_attachment.cluster_AmazonEKSBlockStoragePolicy,
    aws_iam_role_policy_attachment.cluster_AmazonEKSLoadBalancingPolicy,
    aws_iam_role_policy_attachment.cluster_AmazonEKSNetworkingPolicy,
  ]
}

# EKS Access Entries
resource "aws_eks_access_entry" "admin" {
  count = var.create_admin_access_entry ? 1 : 0

  cluster_name  = aws_eks_cluster.main.name
  principal_arn = var.admin_arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "admin" {
  count = var.create_admin_access_entry ? 1 : 0

  cluster_name  = aws_eks_cluster.main.name
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
  principal_arn = var.admin_arn

  access_scope {
    type = "cluster"
  }
}

resource "aws_eks_access_entry" "gitlab" {
  count = var.gitlab_arn != null ? 1 : 0

  cluster_name  = aws_eks_cluster.main.name
  principal_arn = var.gitlab_arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "gitlab" {
  count = var.gitlab_arn != null ? 1 : 0

  cluster_name  = aws_eks_cluster.main.name
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
  principal_arn = var.gitlab_arn

  access_scope {
    type = "cluster"
  }
}

resource "aws_eks_access_entry" "node" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_iam_role.node.arn
  type          = "EC2"
}

resource "aws_eks_access_policy_association" "node" {
  cluster_name  = aws_eks_cluster.main.name
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSAutoNodePolicy"
  principal_arn = aws_iam_role.node.arn

  access_scope {
    type = "cluster"
  }
}

# OIDC Provider
resource "aws_eks_oidc_root_ca_certificate" "this" {
  cluster_name = aws_eks_cluster.main.name
}

# EKS Pod Identity (Optional)
resource "aws_eks_pod_identity_association" "this" {
  count = var.pod_identity_enabled ? 1 : 0

  cluster_name    = aws_eks_cluster.main.name
  namespace       = var.pod_identity_namespace
  service_account = var.pod_identity_service_account
  role_arn        = aws_iam_role.eks_pod_identity[0].arn
}

# IRSA (IAM Roles for Service Accounts) - OIDC Provider
data "tls_certificate" "eks" {
  url = aws_eks_cluster.main.identity[0].oidc[0].issuer
}

resource "aws_iam_openid_connect_provider" "eks" {
  count = var.create_oidc_provider ? 1 : 0

  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.eks.certificates[0].sha1_fingerprint]

  url = aws_eks_cluster.main.identity[0].oidc[0].issuer
}
