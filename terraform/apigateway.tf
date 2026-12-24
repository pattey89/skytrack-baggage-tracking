resource "aws_apigatewayv2_api" "skytrack" {
  name          = "${var.project_name}-${var.environment}-api"
  protocol_type = "HTTP"
  description   = "SkyTrack baggage tracking HTTP API"

  tags = {
    Name = "${var.project_name}-${var.environment}-api"
  }
}

resource "aws_apigatewayv2_vpc_link" "skytrack" {
  name = "${var.project_name}-${var.environment}-vpc-link"

  security_group_ids = [
    aws_security_group.api_gateway.id
  ]

  subnet_ids = [
    aws_subnet.private_a.id,
    aws_subnet.private_b.id
  ]

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-vpc-link"
  }
}

resource "aws_apigatewayv2_integration" "skytrack" {
  api_id                 = aws_apigatewayv2_api.skytrack.id
  integration_type       = "HTTP_PROXY"
  integration_method     = "ANY"
  integration_uri        = aws_lb_listener.http.arn
  connection_type        = "VPC_LINK"
  connection_id          = aws_apigatewayv2_vpc_link.skytrack.id
  payload_format_version = "1.0"
  timeout_milliseconds   = 29000

  request_parameters = {
    "overwrite:path" = "$request.path"
  }
}

resource "aws_apigatewayv2_route" "skytrack" {
  api_id             = aws_apigatewayv2_api.skytrack.id
  route_key          = "$default"
  authorization_type = "AWS_IAM"

  target = "integrations/${aws_apigatewayv2_integration.skytrack.id}"
}

resource "aws_apigatewayv2_stage" "skytrack" {
  api_id      = aws_apigatewayv2_api.skytrack.id
  name        = "$default"
  auto_deploy = true

  default_route_settings {
    throttling_burst_limit = 20
    throttling_rate_limit  = 10
  }

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_gateway.arn

    format = jsonencode({
      requestId               = "$context.requestId"
      requestTime             = "$context.requestTime"
      httpMethod              = "$context.httpMethod"
      routeKey                = "$context.routeKey"
      status                  = "$context.status"
      responseLength          = "$context.responseLength"
      responseLatency         = "$context.responseLatency"
      integrationStatus       = "$context.integration.status"
      integrationLatency      = "$context.integration.latency"
      integrationErrorMessage = "$context.integrationErrorMessage"
      errorMessage            = "$context.error.message"
      errorResponseType       = "$context.error.responseType"
    })
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-api-stage"
  }
}

output "api_gateway_url" {
  description = "SkyTrack API Gateway HTTPS endpoint"
  value       = aws_apigatewayv2_api.skytrack.api_endpoint
}