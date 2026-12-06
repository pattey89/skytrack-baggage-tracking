# ==========================================
# AWS AVAILABILITY ZONES
# ==========================================

data "aws_availability_zones" "available" {
  state = "available"
}

# ==========================================
# SKYTRACK PUBLIC SUBNETS
# ==========================================

resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.skytrack.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-${var.environment}-public-a"
  }
}

resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.skytrack.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-${var.environment}-public-b"
  }
}

# ==========================================
# SKYTRACK PRIVATE SUBNETS
# ==========================================

resource "aws_subnet" "private_a" {
  vpc_id                  = aws_vpc.skytrack.id
  cidr_block              = "10.0.11.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-${var.environment}-private-a"
  }
}

resource "aws_subnet" "private_b" {
  vpc_id                  = aws_vpc.skytrack.id
  cidr_block              = "10.0.12.0/24"
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-${var.environment}-private-b"
  }
}