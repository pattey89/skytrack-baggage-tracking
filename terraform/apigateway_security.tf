
resource "aws_security_group" "api_gateway" {
  name        = "${var.project_name}-${var.environment}-apigateway-sg"
  description = "Security group for API Gateway VPC Link"
  vpc_id      = aws_vpc.skytrack.id

  tags = {
    Name = "${var.project_name}-${var.environment}-apigateway-sg"
  }
}

resource "aws_vpc_security_group_egress_rule" "api_gateway_to_alb" {
  security_group_id            = aws_security_group.api_gateway.id
  referenced_security_group_id = aws_security_group.alb.id

  ip_protocol = "tcp"
  from_port   = 80
  to_port     = 80

  description = "Allow API Gateway VPC Link to reach ALB"
}

resource "aws_vpc_security_group_ingress_rule" "alb_from_api_gateway" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.api_gateway.id

  ip_protocol = "tcp"
  from_port   = 80
  to_port     = 80

  description = "Allow HTTP traffic from API Gateway VPC Link"
}
