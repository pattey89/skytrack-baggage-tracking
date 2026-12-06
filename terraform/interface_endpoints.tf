# ==========================================
# AMAZON ECR API INTERFACE ENDPOINT
# ==========================================

resource "aws_vpc_endpoint" "ecr_api" {
  vpc_id              = aws_vpc.skytrack.id
  service_name        = "com.amazonaws.${var.aws_region}.ecr.api"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids = [
    aws_subnet.private_a.id
  ]

  security_group_ids = [
    aws_security_group.vpc_endpoints.id
  ]

  tags = {
    Name = "${var.project_name}-${var.environment}-ecr-api-endpoint"
  }
}

# ==========================================
# AMAZON ECR DKR INTERFACE ENDPOINT
# ==========================================

resource "aws_vpc_endpoint" "ecr_dkr" {
  vpc_id              = aws_vpc.skytrack.id
  service_name        = "com.amazonaws.${var.aws_region}.ecr.dkr"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids = [
    aws_subnet.private_a.id
  ]

  security_group_ids = [
    aws_security_group.vpc_endpoints.id
  ]

  tags = {
    Name = "${var.project_name}-${var.environment}-ecr-dkr-endpoint"
  }
}

# ==========================================
# CLOUDWATCH LOGS INTERFACE ENDPOINT
# ==========================================

resource "aws_vpc_endpoint" "cloudwatch_logs" {
  vpc_id              = aws_vpc.skytrack.id
  service_name        = "com.amazonaws.${var.aws_region}.logs"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids = [
    aws_subnet.private_a.id
  ]

  security_group_ids = [
    aws_security_group.vpc_endpoints.id
  ]

  tags = {
    Name = "${var.project_name}-${var.environment}-logs-endpoint"
  }
}