
# ==================================================
# ECS MONITORING
# ==================================================

# ECS CPU utilization alarm
resource "aws_cloudwatch_metric_alarm" "ecs_cpu_high" {
  alarm_name          = "${var.project_name}-${var.environment}-ecs-cpu-high"
  alarm_description   = "ECS average CPU utilization is at or above 80 percent"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/ECS"
  metric_name = "CPUUtilization"
  statistic   = "Average"
  unit        = "Percent"

  period              = 60
  evaluation_periods  = 3
  datapoints_to_alarm = 3
  threshold           = 80

  dimensions = {
    ClusterName = aws_ecs_cluster.skytrack.name
    ServiceName = aws_ecs_service.skytrack.name
  }

  treat_missing_data = "missing"

  actions_enabled = true
  alarm_actions   = [aws_sns_topic.operational_alerts.arn]
  ok_actions      = [aws_sns_topic.operational_alerts.arn]

  depends_on = [aws_sns_topic_policy.operational_alerts]
}

# ECS memory utilization alarm
resource "aws_cloudwatch_metric_alarm" "ecs_memory_high" {
  alarm_name          = "${var.project_name}-${var.environment}-ecs-memory-high"
  alarm_description   = "ECS average memory utilization is at or above 80 percent"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/ECS"
  metric_name = "MemoryUtilization"
  statistic   = "Average"
  unit        = "Percent"

  period              = 60
  evaluation_periods  = 3
  datapoints_to_alarm = 3
  threshold           = 80

  dimensions = {
    ClusterName = aws_ecs_cluster.skytrack.name
    ServiceName = aws_ecs_service.skytrack.name
  }

  treat_missing_data = "missing"

  actions_enabled = true
  alarm_actions   = [aws_sns_topic.operational_alerts.arn]
  ok_actions      = [aws_sns_topic.operational_alerts.arn]

  depends_on = [aws_sns_topic_policy.operational_alerts]
}

# ==================================================
# APPLICATION LOAD BALANCER MONITORING
# ==================================================

# Detect unavailable application targets
resource "aws_cloudwatch_metric_alarm" "alb_healthy_hosts_low" {
  alarm_name          = "${var.project_name}-${var.environment}-alb-healthy-hosts-low"
  alarm_description   = "ALB has fewer than one healthy application target"
  comparison_operator = "LessThanThreshold"

  namespace   = "AWS/ApplicationELB"
  metric_name = "HealthyHostCount"
  statistic   = "Minimum"

  period              = 60
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 1

  dimensions = {
    LoadBalancer = aws_lb.skytrack.arn_suffix
    TargetGroup  = aws_lb_target_group.skytrack.arn_suffix
  }

  treat_missing_data = "breaching"

  actions_enabled = true
  alarm_actions   = [aws_sns_topic.operational_alerts.arn]
  ok_actions      = [aws_sns_topic.operational_alerts.arn]

  depends_on = [aws_sns_topic_policy.operational_alerts]
}

# Detect application HTTP 5XX errors
resource "aws_cloudwatch_metric_alarm" "alb_target_5xx_high" {
  alarm_name          = "${var.project_name}-${var.environment}-alb-target-5xx-high"
  alarm_description   = "Application targets returned at least five HTTP 5XX errors within one minute"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/ApplicationELB"
  metric_name = "HTTPCode_Target_5XX_Count"
  statistic   = "Sum"

  period              = 60
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 5

  dimensions = {
    LoadBalancer = aws_lb.skytrack.arn_suffix
    TargetGroup  = aws_lb_target_group.skytrack.arn_suffix
  }

  treat_missing_data = "notBreaching"

  actions_enabled = true
  alarm_actions   = [aws_sns_topic.operational_alerts.arn]
  ok_actions      = [aws_sns_topic.operational_alerts.arn]

  depends_on = [aws_sns_topic_policy.operational_alerts]
}

# Detect slow application responses
resource "aws_cloudwatch_metric_alarm" "alb_response_time_high" {
  alarm_name          = "${var.project_name}-${var.environment}-alb-response-time-high"
  alarm_description   = "Average application target response time is at or above two seconds"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/ApplicationELB"
  metric_name = "TargetResponseTime"
  statistic   = "Average"
  unit        = "Seconds"

  period              = 60
  evaluation_periods  = 3
  datapoints_to_alarm = 3
  threshold           = 2

  dimensions = {
    LoadBalancer = aws_lb.skytrack.arn_suffix
    TargetGroup  = aws_lb_target_group.skytrack.arn_suffix
  }

  treat_missing_data = "notBreaching"

  actions_enabled = true
  alarm_actions   = [aws_sns_topic.operational_alerts.arn]
  ok_actions      = [aws_sns_topic.operational_alerts.arn]

  depends_on = [aws_sns_topic_policy.operational_alerts]
}

# ==================================================
# DYNAMODB MONITORING
# ==================================================

# Detect DynamoDB read throttling
resource "aws_cloudwatch_metric_alarm" "dynamodb_read_throttle" {
  alarm_name          = "${var.project_name}-${var.environment}-dynamodb-read-throttle"
  alarm_description   = "DynamoDB experienced at least one read throttle event"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/DynamoDB"
  metric_name = "ReadThrottleEvents"
  statistic   = "Sum"

  period              = 60
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 1

  dimensions = {
    TableName = aws_dynamodb_table.baggage.name
  }

  treat_missing_data = "notBreaching"

  actions_enabled = true
  alarm_actions   = [aws_sns_topic.operational_alerts.arn]
  ok_actions      = [aws_sns_topic.operational_alerts.arn]

  depends_on = [aws_sns_topic_policy.operational_alerts]
}

# Detect DynamoDB write throttling
resource "aws_cloudwatch_metric_alarm" "dynamodb_write_throttle" {
  alarm_name          = "${var.project_name}-${var.environment}-dynamodb-write-throttle"
  alarm_description   = "DynamoDB experienced at least one write throttle event"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/DynamoDB"
  metric_name = "WriteThrottleEvents"
  statistic   = "Sum"

  period              = 60
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 1

  dimensions = {
    TableName = aws_dynamodb_table.baggage.name
  }

  treat_missing_data = "notBreaching"

  actions_enabled = true
  alarm_actions   = [aws_sns_topic.operational_alerts.arn]
  ok_actions      = [aws_sns_topic.operational_alerts.arn]

  depends_on = [aws_sns_topic_policy.operational_alerts]
}

# Detect DynamoDB system errors by operation
resource "aws_cloudwatch_metric_alarm" "dynamodb_system_errors" {
  for_each = toset([
    "GetItem",
    "PutItem",
    "UpdateItem",
    "Scan"
  ])

  alarm_name          = "${var.project_name}-${var.environment}-dynamodb-system-errors-${lower(each.key)}"
  alarm_description   = "DynamoDB experienced a system error during ${each.key}"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/DynamoDB"
  metric_name = "SystemErrors"
  statistic   = "Sum"

  period              = 60
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 1

  dimensions = {
    TableName = aws_dynamodb_table.baggage.name
    Operation = each.key
  }

  treat_missing_data = "notBreaching"

  actions_enabled = true
  alarm_actions   = [aws_sns_topic.operational_alerts.arn]
  ok_actions      = [aws_sns_topic.operational_alerts.arn]

  depends_on = [aws_sns_topic_policy.operational_alerts]
}
