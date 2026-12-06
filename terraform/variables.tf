
# AWS Region
variable "aws_region" {
  description = "AWS region where SkyTrack resources will be deployed"
  type        = string
  default     = "us-east-1"
}

# Deployment Environment
variable "environment" {
  description = "Deployment environment for SkyTrack"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

# Project Name
variable "project_name" {
  description = "Name of the SkyTrack project"
  type        = string
  default     = "skytrack"
}

# NAT Gateway Configuration
variable "enable_nat_gateway" {
  description = "Enable NAT Gateway for private subnet internet access"
  type        = bool
  default     = false
}
