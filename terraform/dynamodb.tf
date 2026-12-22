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

  # Enable event-driven baggage notifications
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  tags = {
    Name = "${var.project_name}-${var.environment}-baggage"
  }
}