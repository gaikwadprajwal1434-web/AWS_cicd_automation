variable "project_name" {
  description = "Project name used in repository naming."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "repo_names" {
  description = "List of repository names to create. Each is prefixed with project/environment."
  type        = list(string)
}

variable "image_tag_mutability" {
  description = "Tag mutability setting for all repositories. IMMUTABLE is recommended for production."
  type        = string
  default     = "IMMUTABLE"
}

variable "kms_key_arn" {
  description = "ARN of the KMS key used to encrypt ECR images at rest."
  type        = string
}

variable "lifecycle_policy_count" {
  description = "Number of untagged images to retain before the lifecycle policy removes older ones."
  type        = number
  default     = 10
}

variable "tags" {
  description = "Additional tags to apply to ECR repositories."
  type        = map(string)
  default     = {}
}
