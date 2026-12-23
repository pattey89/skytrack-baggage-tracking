
resource "aws_lambda_event_source_mapping" "baggage_stream" {
  event_source_arn = aws_dynamodb_table.baggage.stream_arn
  function_name    = aws_lambda_function.baggage_processor.arn

  enabled           = true
  starting_position = "TRIM_HORIZON"

  batch_size                         = 10
  maximum_batching_window_in_seconds = 0
  parallelization_factor             = 1

  maximum_retry_attempts        = 3
  maximum_record_age_in_seconds = 3600

  bisect_batch_on_function_error = true

  function_response_types = [
    "ReportBatchItemFailures"
  ]

  destination_config {
    on_failure {
      destination_arn = aws_sqs_queue.baggage_failures.arn
    }
  }

  depends_on = [
    aws_iam_role_policy.lambda_baggage_processor
  ]
}
