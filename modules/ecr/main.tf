locals {
  name_prefix = "${var.project_name}-${var.environment}"

  # Build a map for use with for_each
  repos = { for name in var.repo_names : name => name }
}

resource "aws_ecr_repository" "this" {
  for_each = local.repos

  name                 = "${local.name_prefix}-${each.key}"
  image_tag_mutability = var.image_tag_mutability

  # Enable automated vulnerability scanning on every image push
  image_scanning_configuration {
    scan_on_push = true
  }

  # KMS encryption at rest
  encryption_configuration {
    encryption_type = "KMS"
    kms_key         = var.kms_key_arn
  }

  tags = merge(var.tags, {
    Name       = "${local.name_prefix}-${each.key}"
    Repository = each.key
  })
}

# ─────────────────────────────────────────────
# ECR Lifecycle Policy
# Applied to every repository dynamically
# ─────────────────────────────────────────────

resource "aws_ecr_lifecycle_policy" "this" {
  for_each   = aws_ecr_repository.this
  repository = each.value.name

  policy = jsonencode({
    rules = [
      {
        # Remove untagged images beyond the retention count
        rulePriority = 1
        description  = "Remove untagged images, keep last ${var.lifecycle_policy_count}"
        selection = {
          tagStatus   = "untagged"
          countType   = "imageCountMoreThan"
          countNumber = var.lifecycle_policy_count
        }
        action = {
          type = "expire"
        }
      },
      {
        # Keep only the last N tagged images per repository
        rulePriority = 2
        description  = "Keep last ${var.lifecycle_policy_count} tagged images"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["v", "release", "prod", "staging"]
          countType     = "imageCountMoreThan"
          countNumber   = var.lifecycle_policy_count
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}

# ─────────────────────────────────────────────
# ECR Repository Policy
# Restricts pull/push to the current account only
# ─────────────────────────────────────────────

data "aws_caller_identity" "current" {}

resource "aws_ecr_repository_policy" "this" {
  for_each   = aws_ecr_repository.this
  repository = each.value.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowAccountAccess"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action = [
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:BatchCheckLayerAvailability",
          "ecr:PutImage",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload",
          "ecr:DescribeRepositories",
          "ecr:GetRepositoryPolicy",
          "ecr:ListImages",
          "ecr:DeleteRepository",
          "ecr:BatchDeleteImage",
          "ecr:SetRepositoryPolicy",
          "ecr:DeleteRepositoryPolicy",
        ]
      }
    ]
  })
}
