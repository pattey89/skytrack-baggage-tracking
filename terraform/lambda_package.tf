data "archive_file" "baggage_processor" {
  type = "zip"

  source_file = "${path.module}/../lambda/baggage_processor/lambda_function.py"

  output_path = "${path.module}/.terraform/skytrack-baggage-processor.zip"
}