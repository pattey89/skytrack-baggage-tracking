
# ============================================================
# SkyTrack Amazon SNS Topics
# ============================================================

# Baggage event notification topic

resource "aws_sns_topic" "baggage_notifications" {
  name = "${var.project_name}-${var.environment}-baggage-notifications"

  kms_master_key_id = "alias/aws/sns"

  tags = {
    Name = "${var.project_name}-${var.environment}-baggage-notifications"
  }
}

# Infrastructure operational alerts topic

resource "aws_sns_topic" "operational_alerts" {
  name = "${var.project_name}-${var.environment}-operational-alerts"

  tags = {
    Name = "${var.project_name}-${var.environment}-operational-alerts"
  }
}

# ============================================================
# Email Subscriptions
# ============================================================

resource "aws_sns_topic_subscription" "baggage_email" {
  topic_arn = aws_sns_topic.baggage_notifications.arn
  protocol  = "email"
  endpoint  = var.notification_email
}

resource "aws_sns_topic_subscription" "operational_email" {
  topic_arn = aws_sns_topic.operational_alerts.arn
  protocol  = "email"
  endpoint  = var.notification_email
}

# ============================================================
# Optional SMS Subscription
# ============================================================

# INC-005:
# SMS delivery requires an eligible AWS origination identity.
# Disabled by default until registration and verification
# requirements have been satisfied.

resource "aws_sns_topic_subscription" "operational_sms" {
  count = var.enable_sms_notifications ? 1 : 0

  topic_arn = aws_sns_topic.operational_alerts.arn
  protocol  = "sms"
  endpoint  = var.notification_phone
}
