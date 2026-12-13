
variable "aws_region" {
  description = "AWS region for SkyTrack infrastructure"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "skytrack"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "enable_nat_gateway" {
  description = "Enable NAT Gateway for private subnet internet access"
  type        = bool
  default     = false
}

variable "allowed_alb_cidr" {
  description = "Trusted IPv4 CIDR allowed to access the development ALB"
  type        = string

  validation {
    condition = (
      can(cidrnetmask(var.allowed_alb_cidr)) &&
      endswith(var.allowed_alb_cidr, "/32")
    )

    error_message = "Provide a valid IPv4 CIDR with a /32 prefix."
  }
}
