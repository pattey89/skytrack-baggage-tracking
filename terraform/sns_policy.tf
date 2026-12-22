
# ==================================================
# SNS OPERATIONAL ALERTS TOPIC POLICY
# ==================================================

data "aws_caller_identity" "sns_policy_account" {}

data "aws_partition" "sns_policy_partition" {}

data "aws_iam_policy_document" "operational_alerts" {

  # Preserve topic owner access
  statement {
    sid    = "AllowTopicOwnerAccess"
    effect = "Allow"

    principals {
      type = "AWS"
      identifiers = [
        "arn:${data.aws_partition.sns_policy_partition.partition}:iam::${data.aws_caller_identity.sns_policy_account.account_id}:root"
      ]
    }

    actions = [
      "sns:GetTopicAttributes",
      "sns:SetTopicAttributes",
      "sns:AddPermission",
      "sns:RemovePermission",
      "sns:DeleteTopic",
      "sns:Subscribe",
      "sns:ListSubscriptionsByTopic",
      "sns:Publish"
    ]

    resources = [
      aws_sns_topic.operational_alerts.arn
    ]
  }

  # Allow CloudWatch alarms to publish notifications
  statement {
    sid    = "AllowSkyTrackCloudWatchAlarms"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudwatch.amazonaws.com"]
    }

    actions = ["sns:Publish"]

    resources = [
      aws_sns_topic.operational_alerts.arn
    ]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"

      values = [
        data.aws_caller_identity.sns_policy_account.account_id
      ]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"

      values = [
        "arn:${data.aws_partition.sns_policy_partition.partition}:cloudwatch:${var.aws_region}:${data.aws_caller_identity.sns_policy_account.account_id}:alarm:${var.project_name}-${var.environment}-*"
      ]
    }
  }
}

resource "aws_sns_topic_policy" "operational_alerts" {
  arn    = aws_sns_topic.operational_alerts.arn
  policy = data.aws_iam_policy_document.operational_alerts.json
}
