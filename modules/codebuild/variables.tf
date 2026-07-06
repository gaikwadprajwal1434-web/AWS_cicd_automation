variable "project_name" {
  description = "Project name used in resource naming."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "aws_region" {
  description = "AWS region."
  type        = string
}

variable "aws_account_id" {
  description = "AWS account ID."
  type        = string
}

variable "service_role_arn" {
  description = "ARN of the IAM role for CodeBuild to assume."
  type        = string
}

variable "kms_key_arn" {
  description = "ARN of the KMS key for encrypting build artifacts."
  type        = string
}

variable "artifact_bucket_name" {
  description = "Name of the S3 bucket for build artifacts."
  type        = string
}

variable "compute_type" {
  description = "CodeBuild compute type."
  type        = string
  default     = "BUILD_GENERAL1_MEDIUM"
}

variable "build_image" {
  description = "Docker image for the build environment."
  type        = string
  default     = "aws/codebuild/standard:7.0"
}

variable "build_type" {
  description = "Type of CodeBuild environment."
  type        = string
  default     = "LINUX_CONTAINER"
}

variable "privileged_mode" {
  description = "Enable privileged mode for Docker builds."
  type        = bool
  default     = true
}

variable "buildspec_path" {
  description = "Path to the buildspec file within the source repository."
  type        = string
  default     = "buildspec.yml"
}

variable "ecr_repository_urls" {
  description = "Map of ECR repository short names to their full URLs."
  type        = map(string)
}

variable "environment_variables" {
  description = "Additional environment variables to inject into the build."
  type = list(object({
    name  = string
    value = string
    type  = optional(string, "PLAINTEXT")
  }))
  default = []
}

variable "build_timeout" {
  description = "Build timeout in minutes."
  type        = number
  default     = 60
}

variable "queued_timeout" {
  description = "Queued build timeout in minutes."
  type        = number
  default     = 480
}

variable "tags" {
  description = "Additional tags."
  type        = map(string)
  default     = {}
}
