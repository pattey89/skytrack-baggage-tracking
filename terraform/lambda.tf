resource "aws_lambda_function" "baggage_processor" {
  function_name = "${var.project_name}-${var.environment}-baggage-processor"

  description = "Processes DynamoDB baggage events and publishes SNS notifications"

  role = aws_iam_role.lambda_baggage_processor.arn

  runtime       = "python3.12"
  handler       = "lambda_function.lambda_handler"
  architectures = ["x86_64"]

  memory_size = 128
  timeout     = 30

  filename         = data.archive_file.baggage_processor.output_path
  source_code_hash = data.archive_file.baggage_processor.output_base64sha256

  environment {
    variables = {
      SNS_TOPIC_ARN = aws_sns_topic.baggage_notifications.arn
    }
  }

  depends_on = [
    aws_iam_role_policy.lambda_baggage_processor,
    aws_cloudwatch_log_group.lambda_baggage_processor
  ]

  tags = {
    Name = "${var.project_name}-${var.environment}-baggage-processor"
  }
}