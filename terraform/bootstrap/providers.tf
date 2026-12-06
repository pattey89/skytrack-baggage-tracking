
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "SkyTrack"
      Environment = "shared"
      ManagedBy   = "Terraform"
      Purpose     = "Terraform State Management"
    }
  }
}
