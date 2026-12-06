# ==========================================
# SKYTRACK INTERNET GATEWAY
# ==========================================

resource "aws_internet_gateway" "skytrack" {
  vpc_id = aws_vpc.skytrack.id

  tags = {
    Name = "${var.project_name}-${var.environment}-igw"
  }
}