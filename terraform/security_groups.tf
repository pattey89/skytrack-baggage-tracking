# ==========================================
# APPLICATION LOAD BALANCER SECURITY GROUP
# ==========================================

resource "aws_security_group" "alb" {
  name        = "${var.project_name}-${var.environment}-alb-sg"
  description = "Security group for SkyTrack load balancer"
  vpc_id      = aws_vpc.skytrack.id

  tags = {
    Name = "${var.project_name}-${var.environment}-alb-sg"
  }
}

# ==========================================
# ECS SECURITY GROUP
# ==========================================

resource "aws_security_group" "ecs" {
  name        = "${var.project_name}-${var.environment}-ecs-sg"
  description = "Security group for SkyTrack ECS containers"
  vpc_id      = aws_vpc.skytrack.id

  tags = {
    Name = "${var.project_name}-${var.environment}-ecs-sg"
  }
}

# Allow internet users to access ALB over HTTP

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow inbound HTTP from internet"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

# Allow ALB to send traffic to ECS containers

resource "aws_vpc_security_group_egress_rule" "alb_to_ecs" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.ecs.id
  description                  = "Allow ALB traffic to ECS"
  from_port                    = 5000
  to_port                      = 5000
  ip_protocol                  = "tcp"
}

# Allow ECS to receive traffic only from ALB

resource "aws_vpc_security_group_ingress_rule" "ecs_from_alb" {
  security_group_id            = aws_security_group.ecs.id
  referenced_security_group_id = aws_security_group.alb.id
  description                  = "Allow application traffic from ALB"
  from_port                    = 5000
  to_port                      = 5000
  ip_protocol                  = "tcp"
}

# ==========================================
# RESTRICTED ECS OUTBOUND RULES
# ==========================================

# Allow ECS to download container image layers from S3

resource "aws_vpc_security_group_egress_rule" "ecs_to_s3" {
  security_group_id = aws_security_group.ecs.id
  description       = "Allow HTTPS to Amazon S3"
  prefix_list_id    = aws_vpc_endpoint.s3.prefix_list_id
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

# Allow ECS to communicate with DynamoDB

resource "aws_vpc_security_group_egress_rule" "ecs_to_dynamodb" {
  security_group_id = aws_security_group.ecs.id
  description       = "Allow HTTPS to Amazon DynamoDB"
  prefix_list_id    = aws_vpc_endpoint.dynamodb.prefix_list_id
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

# Allow ECS to communicate with private interface endpoints

resource "aws_vpc_security_group_egress_rule" "ecs_to_endpoints" {
  security_group_id            = aws_security_group.ecs.id
  referenced_security_group_id = aws_security_group.vpc_endpoints.id
  description                  = "Allow HTTPS to private VPC endpoints"
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
}