
data "aws_iam_policy_document" "ecs_dynamodb" {
  statement {
    sid    = "AccessSkyTrackBaggageTable"
    effect = "Allow"

    actions = [
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "dynamodb:UpdateItem",
      "dynamodb:Scan"
    ]

    resources = [
      aws_dynamodb_table.baggage.arn
    ]
  }
}

resource "aws_iam_role_policy" "ecs_dynamodb" {
  name = "${var.project_name}-${var.environment}-dynamodb-policy"

  role   = aws_iam_role.ecs_task.id
  policy = data.aws_iam_policy_document.ecs_dynamodb.json
}
