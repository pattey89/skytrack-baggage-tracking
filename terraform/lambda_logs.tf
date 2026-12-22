resource "aws_cloudwatch_log_group" "lambda_baggage_processor" {
  name = "/aws/lambda/${var.project_name}-${var.environment}-baggage-processor"

  retention_in_days = 7

  tags = {
    Name = "${var.project_name}-${var.environment}-lambda-logs"
  }
}