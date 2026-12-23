
# ==================================================
# SQS FAILURE DESTINATION
# ==================================================

resource "aws_sqs_queue" "baggage_failures" {
  name = "${var.project_name}-${var.environment}-baggage-failures"

  message_retention_seconds  = 1209600
  visibility_timeout_seconds = 60
  receive_wait_time_seconds  = 20

  sqs_managed_sse_enabled = true

  tags = {
    Name    = "${var.project_name}-${var.environment}-baggage-failures"
    Purpose = "Lambda stream processing failure destination"
  }
}
