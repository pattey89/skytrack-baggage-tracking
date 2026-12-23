
data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "lambda_baggage_processor" {
  name = "${var.project_name}-${var.environment}-lambda-baggage-role"

  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json

  tags = {
    Name = "${var.project_name}-${var.environment}-lambda-baggage-role"
  }
}

data "aws_kms_alias" "sns" {
  name = "alias/aws/sns"
}

data "aws_iam_policy_document" "lambda_baggage_processor" {

  statement {
    sid    = "ReadBaggageStream"
    effect = "Allow"

    actions = [
      "dynamodb:DescribeStream",
      "dynamodb:GetRecords",
      "dynamodb:GetShardIterator"
    ]

    resources = [
      aws_dynamodb_table.baggage.stream_arn
    ]
  }

  statement {
    sid    = "ListDynamoDBStreams"
    effect = "Allow"

    actions = [
      "dynamodb:ListStreams"
    ]

    resources = ["*"]
  }

  statement {
    sid    = "PublishBaggageNotifications"
    effect = "Allow"

    actions = [
      "sns:Publish"
    ]

    resources = [
      aws_sns_topic.baggage_notifications.arn
    ]
  }

  statement {
    sid    = "AccessSNSKey"
    effect = "Allow"

    actions = [
      "kms:Decrypt",
      "kms:GenerateDataKey"
    ]

    resources = [
      data.aws_kms_alias.sns.target_key_arn
    ]

    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["sns.${var.aws_region}.amazonaws.com"]
    }
  }

  statement {
    sid    = "WriteLambdaLogs"
    effect = "Allow"

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]

    resources = [
      "${aws_cloudwatch_log_group.lambda_baggage_processor.arn}:*"
    ]
  }

  statement {
    sid    = "SendFailedBaggageEvents"
    effect = "Allow"

    actions = [
      "sqs:SendMessage"
    ]

    resources = [
      aws_sqs_queue.baggage_failures.arn
    ]
  }
}

resource "aws_iam_role_policy" "lambda_baggage_processor" {
  name = "${var.project_name}-${var.environment}-lambda-baggage-policy"

  role   = aws_iam_role.lambda_baggage_processor.id
  policy = data.aws_iam_policy_document.lambda_baggage_processor.json
}
