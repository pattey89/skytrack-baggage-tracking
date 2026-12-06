# ==========================================
# VPC INTERFACE ENDPOINT SECURITY GROUP
# ==========================================

resource "aws_security_group" "vpc_endpoints" {
  name        = "${var.project_name}-${var.environment}-endpoints-sg"
  description = "Security group for SkyTrack VPC interface endpoints"
  vpc_id      = aws_vpc.skytrack.id

  tags = {
    Name = "${var.project_name}-${var.environment}-endpoints-sg"
  }
}

# Allow HTTPS connections from ECS containers only

resource "aws_vpc_security_group_ingress_rule" "endpoints_from_ecs" {
  security_group_id            = aws_security_group.vpc_endpoints.id
  referenced_security_group_id = aws_security_group.ecs.id
  description                  = "Allow HTTPS from SkyTrack ECS containers"
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
}