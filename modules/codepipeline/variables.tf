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

variable "pipeline_role_arn" {
  description = "ARN of the IAM role for CodePipeline."
  type        = string
}

variable "kms_key_arn" {
  description = "ARN of the KMS key for encrypting pipeline artifacts in S3."
  type        = string
}

variable "source_provider" {
  description = "Pipeline source provider (CodeStarSourceConnection or CodeCommit)."
  type        = string
  default     = "CodeStarSourceConnection"
}

variable "codestar_connection_arn" {
  description = "ARN of the CodeStar connection for GitHub/Bitbucket source."
  type        = string
  default     = ""
}

variable "source_repo_id" {
  description = "Source repository ID (owner/repo for GitHub, or name for CodeCommit)."
  type        = string
}

variable "source_branch" {
  description = "Branch to track for pipeline triggers."
  type        = string
  default     = "main"
}

variable "codebuild_project_name" {
  description = "Name of the CodeBuild project to invoke in the Build stage."
  type        = string
}

variable "codedeploy_app_name" {
  description = "Name of the CodeDeploy application for the Deploy stage."
  type        = string
}

variable "codedeploy_deployment_group_name" {
  description = "Name of the CodeDeploy deployment group for the Deploy stage."
  type        = string
}

variable "restart_execution_on_update" {
  description = "Restart in-progress pipeline executions when the pipeline is updated."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags."
  type        = map(string)
  default     = {}
}
