
# ==================================================
# SKYTRACK CLOUDWATCH DASHBOARD
# ==================================================

resource "aws_cloudwatch_dashboard" "skytrack" {
  dashboard_name = "${var.project_name}-${var.environment}-monitoring"

  dashboard_body = jsonencode({
    start          = "-PT3H"
    periodOverride = "inherit"

    widgets = [

      # ==============================================
      # DASHBOARD HEADER
      # ==============================================

      {
        type   = "text"
        x      = 0
        y      = 0
        width  = 24
        height = 2

        properties = {
          markdown = "# SkyTrack - Operational Monitoring\nCentralized monitoring for ECS Fargate, Application Load Balancer and DynamoDB.\nEnvironment: ${var.environment} | Managed by Terraform"
        }
      },

      # ==============================================
      # ALARM STATUS
      # ==============================================

      {
        type   = "alarm"
        x      = 0
        y      = 2
        width  = 24
        height = 5

        properties = {
          title = "SkyTrack CloudWatch Alarm Status"

          alarms = concat(
            [
              aws_cloudwatch_metric_alarm.ecs_cpu_high.arn,
              aws_cloudwatch_metric_alarm.ecs_memory_high.arn,
              aws_cloudwatch_metric_alarm.alb_healthy_hosts_low.arn,
              aws_cloudwatch_metric_alarm.alb_target_5xx_high.arn,
              aws_cloudwatch_metric_alarm.alb_response_time_high.arn,
              aws_cloudwatch_metric_alarm.dynamodb_read_throttle.arn,
              aws_cloudwatch_metric_alarm.dynamodb_write_throttle.arn
            ],
            [
              for alarm in aws_cloudwatch_metric_alarm.dynamodb_system_errors :
              alarm.arn
            ]
          )
        }
      },

      # ==============================================
      # ECS CPU UTILIZATION
      # ==============================================

      {
        type   = "metric"
        x      = 0
        y      = 7
        width  = 12
        height = 6

        properties = {
          title   = "ECS CPU Utilization"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          period  = 60
          stat    = "Average"

          metrics = [
            [
              "AWS/ECS",
              "CPUUtilization",
              "ClusterName",
              aws_ecs_cluster.skytrack.name,
              "ServiceName",
              aws_ecs_service.skytrack.name
            ]
          ]

          yAxis = {
            left = {
              min = 0
              max = 100
            }
          }

          annotations = {
            horizontal = [
              {
                label = "CPU Alarm Threshold"
                value = 80
              }
            ]
          }
        }
      },

      # ==============================================
      # ECS MEMORY UTILIZATION
      # ==============================================

      {
        type   = "metric"
        x      = 12
        y      = 7
        width  = 12
        height = 6

        properties = {
          title   = "ECS Memory Utilization"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          period  = 60
          stat    = "Average"

          metrics = [
            [
              "AWS/ECS",
              "MemoryUtilization",
              "ClusterName",
              aws_ecs_cluster.skytrack.name,
              "ServiceName",
              aws_ecs_service.skytrack.name
            ]
          ]

          yAxis = {
            left = {
              min = 0
              max = 100
            }
          }

          annotations = {
            horizontal = [
              {
                label = "Memory Alarm Threshold"
                value = 80
              }
            ]
          }
        }
      },

      # ==============================================
      # ALB HEALTHY AND UNHEALTHY TARGETS
      # ==============================================

      {
        type   = "metric"
        x      = 0
        y      = 13
        width  = 12
        height = 6

        properties = {
          title   = "ALB Target Health"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          period  = 60

          metrics = [
            [
              "AWS/ApplicationELB",
              "HealthyHostCount",
              "LoadBalancer",
              aws_lb.skytrack.arn_suffix,
              "TargetGroup",
              aws_lb_target_group.skytrack.arn_suffix,
              {
                stat  = "Minimum"
                label = "Healthy Targets"
              }
            ],
            [
              "AWS/ApplicationELB",
              "UnHealthyHostCount",
              "LoadBalancer",
              aws_lb.skytrack.arn_suffix,
              "TargetGroup",
              aws_lb_target_group.skytrack.arn_suffix,
              {
                stat  = "Maximum"
                label = "Unhealthy Targets"
              }
            ]
          ]

          yAxis = {
            left = {
              min = 0
            }
          }
        }
      },

      # ==============================================
      # ALB RESPONSE TIME
      # ==============================================

      {
        type   = "metric"
        x      = 12
        y      = 13
        width  = 12
        height = 6

        properties = {
          title   = "ALB Target Response Time"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          period  = 60

          metrics = [
            [
              "AWS/ApplicationELB",
              "TargetResponseTime",
              "LoadBalancer",
              aws_lb.skytrack.arn_suffix,
              "TargetGroup",
              aws_lb_target_group.skytrack.arn_suffix,
              {
                stat  = "Average"
                label = "Average Response Time"
              }
            ],
            [
              "AWS/ApplicationELB",
              "TargetResponseTime",
              "LoadBalancer",
              aws_lb.skytrack.arn_suffix,
              "TargetGroup",
              aws_lb_target_group.skytrack.arn_suffix,
              {
                stat  = "p95"
                label = "95th Percentile"
              }
            ]
          ]

          annotations = {
            horizontal = [
              {
                label = "Average Response Time Alarm Threshold"
                value = 2
              }
            ]
          }
        }
      },

      # ==============================================
      # ALB REQUEST COUNT
      # ==============================================

      {
        type   = "metric"
        x      = 0
        y      = 19
        width  = 12
        height = 6

        properties = {
          title   = "ALB Request Count"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          period  = 60
          stat    = "Sum"

          metrics = [
            [
              "AWS/ApplicationELB",
              "RequestCount",
              "LoadBalancer",
              aws_lb.skytrack.arn_suffix
            ]
          ]
        }
      },

      # ==============================================
      # ALB AND APPLICATION ERRORS
      # ==============================================

      {
        type   = "metric"
        x      = 12
        y      = 19
        width  = 12
        height = 6

        properties = {
          title   = "ALB and Application HTTP Errors"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          period  = 60
          stat    = "Sum"

          metrics = [
            [
              "AWS/ApplicationELB",
              "HTTPCode_Target_5XX_Count",
              "LoadBalancer",
              aws_lb.skytrack.arn_suffix,
              "TargetGroup",
              aws_lb_target_group.skytrack.arn_suffix,
              {
                label = "Application 5XX Errors"
              }
            ],
            [
              "AWS/ApplicationELB",
              "HTTPCode_ELB_5XX_Count",
              "LoadBalancer",
              aws_lb.skytrack.arn_suffix,
              {
                label = "Load Balancer 5XX Errors"
              }
            ],
            [
              "AWS/ApplicationELB",
              "HTTPCode_Target_4XX_Count",
              "LoadBalancer",
              aws_lb.skytrack.arn_suffix,
              "TargetGroup",
              aws_lb_target_group.skytrack.arn_suffix,
              {
                label = "Application 4XX Errors"
              }
            ]
          ]
        }
      },

      # ==============================================
      # DYNAMODB CAPACITY CONSUMPTION
      # ==============================================

      {
        type   = "metric"
        x      = 0
        y      = 25
        width  = 12
        height = 6

        properties = {
          title   = "DynamoDB Consumed Capacity"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          period  = 60
          stat    = "Sum"

          metrics = [
            [
              "AWS/DynamoDB",
              "ConsumedReadCapacityUnits",
              "TableName",
              aws_dynamodb_table.baggage.name,
              {
                label = "Read Capacity Units"
              }
            ],
            [
              "AWS/DynamoDB",
              "ConsumedWriteCapacityUnits",
              "TableName",
              aws_dynamodb_table.baggage.name,
              {
                label = "Write Capacity Units"
              }
            ]
          ]
        }
      },

      # ==============================================
      # DYNAMODB THROTTLING
      # ==============================================

      {
        type   = "metric"
        x      = 12
        y      = 25
        width  = 12
        height = 6

        properties = {
          title   = "DynamoDB Throttle Events"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          period  = 60
          stat    = "Sum"

          metrics = [
            [
              "AWS/DynamoDB",
              "ReadThrottleEvents",
              "TableName",
              aws_dynamodb_table.baggage.name,
              {
                label = "Read Throttling"
              }
            ],
            [
              "AWS/DynamoDB",
              "WriteThrottleEvents",
              "TableName",
              aws_dynamodb_table.baggage.name,
              {
                label = "Write Throttling"
              }
            ]
          ]

          annotations = {
            horizontal = [
              {
                label = "Throttle Alarm Threshold"
                value = 1
              }
            ]
          }
        }
      },

      # ==============================================
      # DYNAMODB SYSTEM ERRORS
      # ==============================================

      {
        type   = "metric"
        x      = 0
        y      = 31
        width  = 12
        height = 6

        properties = {
          title   = "DynamoDB System Errors by Operation"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          period  = 60
          stat    = "Sum"

          metrics = [
            for operation in [
              "GetItem",
              "PutItem",
              "UpdateItem",
              "Scan"
              ] : [
              "AWS/DynamoDB",
              "SystemErrors",
              "TableName",
              aws_dynamodb_table.baggage.name,
              "Operation",
              operation,
              {
                label = operation
              }
            ]
          ]
        }
      },

      # ==============================================
      # DYNAMODB REQUEST LATENCY
      # ==============================================

      {
        type   = "metric"
        x      = 12
        y      = 31
        width  = 12
        height = 6

        properties = {
          title   = "DynamoDB Successful Request Latency"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          period  = 60
          stat    = "Average"

          metrics = [
            for operation in [
              "GetItem",
              "PutItem",
              "UpdateItem",
              "Scan"
              ] : [
              "AWS/DynamoDB",
              "SuccessfulRequestLatency",
              "TableName",
              aws_dynamodb_table.baggage.name,
              "Operation",
              operation,
              {
                label = operation
              }
            ]
          ]
        }
      }
    ]
  })
}
