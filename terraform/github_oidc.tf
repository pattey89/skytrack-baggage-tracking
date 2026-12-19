# ==========================================
# EXISTING GITHUB OIDC PROVIDER
# ==========================================

data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

# ==========================================
# GITHUB ACTIONS TRUST POLICY
# ==========================================

data "aws_iam_policy_document" "github_assume_role" {
  statement {
    sid     = "AllowSkyTrackGitHubActions"
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type = "Federated"

      identifiers = [
        data.aws_iam_openid_connect_provider.github.arn
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"

      values = [
        "repo:pattey89@149340338/skytrack-baggage-tracking@1458368646:ref:refs/heads/main"
      ]
    }
  }
}

# ==========================================
# GITHUB DEPLOYMENT ROLE
# ==========================================

resource "aws_iam_role" "github_deployment" {
  name = "${var.project_name}-${var.environment}-github-deployment-role"

  assume_role_policy = data.aws_iam_policy_document.github_assume_role.json

  max_session_duration = 3600

  tags = {
    Name = "${var.project_name}-${var.environment}-github-deployment-role"
  }
}

# ==========================================
# GITHUB DEPLOYMENT PERMISSIONS
# ==========================================

data "aws_iam_policy_document" "github_deployment" {

  statement {
    sid       = "ECRAuthentication"
    effect    = "Allow"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid    = "PublishSkyTrackImages"
    effect = "Allow"

    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage",
      "ecr:DescribeImages",
      "ecr:DescribeImageScanFindings"
    ]

    resources = [
      aws_ecr_repository.skytrack.arn
    ]
  }

  statement {
    sid    = "ManageTaskDefinitions"
    effect = "Allow"

    actions = [
      "ecs:RegisterTaskDefinition",
      "ecs:DescribeTaskDefinition"
    ]

    resources = ["*"]
  }

  statement {
    sid    = "DeploySkyTrackService"
    effect = "Allow"

    actions = [
      "ecs:UpdateService",
      "ecs:DescribeServices"
    ]

    resources = [
      aws_ecs_service.skytrack.id
    ]
  }

  statement {
    sid    = "PassSkyTrackECSRoles"
    effect = "Allow"

    actions = [
      "iam:PassRole"
    ]

    resources = [
      aws_iam_role.ecs_execution.arn,
      aws_iam_role.ecs_task.arn
    ]

    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["ecs-tasks.amazonaws.com"]
    }
  }
}

# ==========================================
# ATTACH DEPLOYMENT POLICY
# ==========================================

resource "aws_iam_role_policy" "github_deployment" {
  name = "${var.project_name}-${var.environment}-github-deployment-policy"

  role   = aws_iam_role.github_deployment.id
  policy = data.aws_iam_policy_document.github_deployment.json
}

# ==========================================
# DEPLOYMENT ROLE OUTPUT
# ==========================================

output "github_deployment_role_arn" {
  description = "IAM role ARN for GitHub Actions deployment"
  value       = aws_iam_role.github_deployment.arn
}