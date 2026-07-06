# ─────────────────────────────────────────────
# ECR Outputs
# ─────────────────────────────────────────────

output "ecr_repository_urls" {
  description = "Map of ECR repository names to their full URLs."
  value       = module.ecr.repository_urls
}

output "ecr_repository_arns" {
  description = "Map of ECR repository names to their ARNs."
  value       = module.ecr.repository_arns
}

# ─────────────────────────────────────────────
# CodeBuild Outputs
# ─────────────────────────────────────────────

output "codebuild_project_name" {
  description = "Name of the CodeBuild project."
  value       = module.codebuild.project_name
}

output "codebuild_project_arn" {
  description = "ARN of the CodeBuild project."
  value       = module.codebuild.project_arn
}

# ─────────────────────────────────────────────
# CodeDeploy Outputs
# ─────────────────────────────────────────────

output "codedeploy_app_name" {
  description = "Name of the CodeDeploy application."
  value       = module.codedeploy.app_name
}

output "codedeploy_deployment_group_name" {
  description = "Name of the CodeDeploy deployment group."
  value       = module.codedeploy.deployment_group_name
}

# ─────────────────────────────────────────────
# CodePipeline Outputs
# ─────────────────────────────────────────────

output "codepipeline_arn" {
  description = "ARN of the CodePipeline pipeline."
  value       = module.codepipeline.pipeline_arn
}

output "codepipeline_name" {
  description = "Name of the CodePipeline pipeline."
  value       = module.codepipeline.pipeline_name
}

output "artifact_bucket_name" {
  description = "Name of the S3 bucket used to store pipeline artifacts."
  value       = module.codepipeline.artifact_bucket_name
}

output "artifact_bucket_arn" {
  description = "ARN of the S3 artifact bucket."
  value       = module.codepipeline.artifact_bucket_arn
}

# ─────────────────────────────────────────────
# KMS Outputs
# ─────────────────────────────────────────────

output "kms_key_arn" {
  description = "ARN of the KMS key used for encrypting pipeline artifacts and ECR images."
  value       = module.iam.kms_key_arn
}

output "kms_key_id" {
  description = "ID of the KMS key."
  value       = module.iam.kms_key_id
}

# ─────────────────────────────────────────────
# IAM Outputs
# ─────────────────────────────────────────────

output "codepipeline_role_arn" {
  description = "ARN of the IAM role assumed by CodePipeline."
  value       = module.iam.codepipeline_role_arn
}

output "codebuild_role_arn" {
  description = "ARN of the IAM role assumed by CodeBuild."
  value       = module.iam.codebuild_role_arn
}

output "codedeploy_role_arn" {
  description = "ARN of the IAM role assumed by CodeDeploy."
  value       = module.iam.codedeploy_role_arn
}
