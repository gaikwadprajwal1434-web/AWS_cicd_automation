# ─────────────────────────────────────────────
# Core Project Variables
# ─────────────────────────────────────────────

variable "project_name" {
  description = "Name of the project. Used as a prefix in all resource naming conventions."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "project_name must be lowercase alphanumeric characters and hyphens only."
  }
}

variable "environment" {
  description = "Deployment environment (e.g., dev, staging, prod)."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "aws_region" {
  description = "AWS region where all resources will be provisioned."
  type        = string
  default     = "us-east-1"
}

variable "owner" {
  description = "Team or individual responsible for the resources. Used in default tags."
  type        = string
}

variable "cost_center" {
  description = "Cost center code for billing attribution. Used in default tags."
  type        = string
}

# ─────────────────────────────────────────────
# ECR Variables
# ─────────────────────────────────────────────

variable "ecr_repo_names" {
  description = "List of ECR repository names to create. Each name will be prefixed with project and environment."
  type        = list(string)
}

variable "ecr_image_tag_mutability" {
  description = "Image tag mutability setting for ECR repositories. IMMUTABLE is recommended for production."
  type        = string
  default     = "IMMUTABLE"

  validation {
    condition     = contains(["MUTABLE", "IMMUTABLE"], var.ecr_image_tag_mutability)
    error_message = "ecr_image_tag_mutability must be MUTABLE or IMMUTABLE."
  }
}

variable "ecr_lifecycle_policy_count" {
  description = "Number of untagged images to retain in ECR before lifecycle policy removes old ones."
  type        = number
  default     = 10
}

# ─────────────────────────────────────────────
# CodeBuild Variables
# ─────────────────────────────────────────────

variable "codebuild_compute_type" {
  description = "CodeBuild environment compute type (e.g., BUILD_GENERAL1_SMALL, BUILD_GENERAL1_MEDIUM)."
  type        = string
  default     = "BUILD_GENERAL1_MEDIUM"
}

variable "codebuild_image" {
  description = "Docker image to use for CodeBuild build environment."
  type        = string
  default     = "aws/codebuild/standard:7.0"
}

variable "codebuild_type" {
  description = "Type of CodeBuild environment (LINUX_CONTAINER, ARM_CONTAINER, etc.)."
  type        = string
  default     = "LINUX_CONTAINER"
}

variable "codebuild_privileged_mode" {
  description = "Whether to enable privileged mode (required for Docker-in-Docker builds)."
  type        = bool
  default     = true
}

variable "codebuild_environment_variables" {
  description = "Additional environment variables to inject into CodeBuild projects."
  type = list(object({
    name  = string
    value = string
    type  = optional(string, "PLAINTEXT")
  }))
  default = []
}

variable "buildspec_path" {
  description = "Path to the buildspec YAML file within the source repository."
  type        = string
  default     = "buildspec.yml"
}

# ─────────────────────────────────────────────
# CodeDeploy Variables
# ─────────────────────────────────────────────

variable "codedeploy_compute_platform" {
  description = "Compute platform for CodeDeploy (Server, Lambda, or ECS)."
  type        = string
  default     = "ECS"

  validation {
    condition     = contains(["Server", "Lambda", "ECS"], var.codedeploy_compute_platform)
    error_message = "codedeploy_compute_platform must be Server, Lambda, or ECS."
  }
}

variable "codedeploy_deployment_config" {
  description = "CodeDeploy deployment configuration name."
  type        = string
  default     = "CodeDeployDefault.ECSAllAtOnce"
}

variable "ecs_cluster_name" {
  description = "Name of the ECS cluster to deploy into."
  type        = string
}

variable "ecs_service_name" {
  description = "Name of the ECS service to deploy."
  type        = string
}

variable "alb_listener_arns" {
  description = "ARNs of the ALB listeners (prod and test) for ECS blue/green deployments."
  type = object({
    prod = string
    test = string
  })
}

variable "target_group_names" {
  description = "Names of the ALB target groups for blue/green (blue and green)."
  type = object({
    blue  = string
    green = string
  })
}

# ─────────────────────────────────────────────
# CodePipeline / Source Variables
# ─────────────────────────────────────────────

variable "source_provider" {
  description = "Source provider for CodePipeline stage (CodeStarSourceConnection for GitHub/Bitbucket, or CodeCommit)."
  type        = string
  default     = "CodeStarSourceConnection"

  validation {
    condition     = contains(["CodeStarSourceConnection", "CodeCommit"], var.source_provider)
    error_message = "source_provider must be CodeStarSourceConnection or CodeCommit."
  }
}

variable "codestar_connection_arn" {
  description = "ARN of the AWS CodeStar Connection to GitHub/Bitbucket. Required when source_provider is CodeStarSourceConnection."
  type        = string
  default     = ""
}

variable "source_repo_id" {
  description = "Source repository identifier. For GitHub: 'owner/repo'. For CodeCommit: repository name."
  type        = string
}

variable "source_branch" {
  description = "Source branch to track for pipeline triggers."
  type        = string
  default     = "main"
}

variable "pipeline_restart_execution_on_update" {
  description = "Whether to restart an in-progress pipeline execution when the pipeline is updated."
  type        = bool
  default     = false
}

# ─────────────────────────────────────────────
# KMS Variables
# ─────────────────────────────────────────────

variable "kms_deletion_window_days" {
  description = "Waiting period in days before KMS key deletion (7–30)."
  type        = number
  default     = 30

  validation {
    condition     = var.kms_deletion_window_days >= 7 && var.kms_deletion_window_days <= 30
    error_message = "kms_deletion_window_days must be between 7 and 30."
  }
}
