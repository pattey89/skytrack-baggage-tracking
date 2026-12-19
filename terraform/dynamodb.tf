
resource "aws_dynamodb_table" "baggage" {
  name         = "${var.project_name}-${var.environment}-baggage"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "bag_tag"

  attribute {
    name = "bag_tag"
    type = "S"
  }

  server_side_encryption {
    enabled = true
  }

  point_in_time_recovery {
    enabled = true
  }

  deletion_protection_enabled = true

  tags = {
    Name = "${var.project_name}-${var.environment}-baggage"
  }
}
