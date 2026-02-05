# =============================================================================
# GITLAB CI/CD INTEGRATION (OIDC + Deployment Role)
# =============================================================================
# These resources are provisioned here because VPC is the first module deployed
# to any workload account. They are account-level singletons.
# =============================================================================

# -----------------------------------------------------------------------------
# GitLab OIDC Provider
# -----------------------------------------------------------------------------
resource "aws_iam_openid_connect_provider" "gitlab" {
  url             = "https://source.imigrasi.go.id"
  client_id_list  = ["https://source.imigrasi.go.id"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]

  tags = {
    Name = "gitlab-oidc-provider"
  }
}

# -----------------------------------------------------------------------------
# GitLab Deployment Role
# -----------------------------------------------------------------------------
resource "aws_iam_role" "gitlab_deployment" {
  name        = "GitlabDeploymentRole"
  description = "Role assumed by GitLab CI/CD pipelines via OIDC"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.gitlab.arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringLike = {
            "source.imigrasi.go.id:sub" = var.gitlab_allowed_subjects
          }
        }
      }
    ]
  })

  tags = {
    Name = "gitlab-deployment-role"
  }
}

# -----------------------------------------------------------------------------
# GitLab Deployment Policy (Customer Managed)
# -----------------------------------------------------------------------------
resource "aws_iam_policy" "gitlab_deployment" {
  name        = "GitlabDeploymentPolicy"
  description = "Policy for GitLab CI/CD deployments"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "SSMAccess"
        Effect = "Allow"
        Action = [
          "ssm:DescribeInstanceInformation",
          "ssm:DescribeSessions",
          "ssm:ListCommandInvocations",
          "ssm:GetCommandInvocation",
          "ssm:GetConnectionStatus",
          "ssm:SendCommand",
          "ssm:StartSession",
          "ssm:TerminateSession",
          "ssm:PutParameter",
          "ssm:GetParameter",
          "ssm:GetParameters",
          "ssm:GetParameterHistory",
          "ssm:DeleteParameter"
        ]
        Resource = "*"
      },
      {
        Sid    = "EC2DescribeForSSM"
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeTags"
        ]
        Resource = "*"
      },
      {
        Sid    = "CloudWatchLogsAccess"
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Name = "gitlab-deployment-policy"
  }
}

resource "aws_iam_role_policy_attachment" "gitlab_deployment" {
  role       = aws_iam_role.gitlab_deployment.name
  policy_arn = aws_iam_policy.gitlab_deployment.arn
}
