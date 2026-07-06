variable "project_name" {
  description = "Project name used in resource naming."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "aws_region" {
  description = "AWS region for resource ARN construction."
  type        = string
}

variable "aws_account_id" {
  description = "AWS account ID for resource ARN construction."
  type        = string
}

variable "artifact_bucket_arn" {
  description = "ARN of the S3 artifact bucket that IAM roles need access to."
  type        = string
}

variable "ecr_repository_arns" {
  description = "List of ECR repository ARNs that CodeBuild needs push/pull access to."
  type        = list(string)
}

variable "kms_deletion_window_days" {
  description = "KMS key deletion window in days."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Additional tags to apply to IAM resources."
  type        = map(string)
  default     = {}
}
