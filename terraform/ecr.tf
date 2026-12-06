# ==========================================
# Amazon ECR Repository
# ==========================================

resource "aws_ecr_repository" "skytrack" {
  name                 = "${var.project_name}-${var.environment}"
  image_tag_mutability = "IMMUTABLE"
  force_delete         = false

  # Encryption at rest
  encryption_configuration {
    encryption_type = "AES256"
  }

  # Automatic vulnerability scanning
  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-ecr"
  }
}

# ==========================================
# ECR Lifecycle Policy
# ==========================================

resource "aws_ecr_lifecycle_policy" "skytrack" {
  repository = aws_ecr_repository.skytrack.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Retain only the 10 most recent images"

        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = 10
        }

        action = {
          type = "expire"
        }
      }
    ]
  })
}