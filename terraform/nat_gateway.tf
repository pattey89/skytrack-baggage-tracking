
# Elastic IP for NAT Gateway
resource "aws_eip" "nat" {
  count  = var.enable_nat_gateway ? 1 : 0
  domain = "vpc"

  tags = {
    Name = "${var.project_name}-${var.environment}-nat-eip"
  }
}

# NAT Gateway
resource "aws_nat_gateway" "skytrack" {
  count = var.enable_nat_gateway ? 1 : 0

  allocation_id     = aws_eip.nat[0].id
  subnet_id         = aws_subnet.public_a.id
  connectivity_type = "public"

  depends_on = [aws_internet_gateway.skytrack]

  tags = {
    Name = "${var.project_name}-${var.environment}-nat"
  }
}
