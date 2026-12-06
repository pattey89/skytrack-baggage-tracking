
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "SkyTrack"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}
