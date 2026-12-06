
# ==========================================
# KMS KEY FOR TERRAFORM REMOTE STATE
# ==========================================

resource "aws_kms_key" "terraform_state" {
  description              = "Customer-managed KMS key for SkyTrack Terraform state"
  key_usage                = "ENCRYPT_DECRYPT"
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  deletion_window_in_days  = 30
  enable_key_rotation      = true

  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name    = "skytrack-terraform-state-kms"
    Purpose = "Terraform State Encryption"
  }
}

# ==========================================
# KMS KEY ALIAS
# ==========================================

resource "aws_kms_alias" "terraform_state" {
  name          = "alias/skytrack-terraform-state"
  target_key_id = aws_kms_key.terraform_state.key_id
}
