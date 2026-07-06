output "codepipeline_role_arn" {
  description = "ARN of the IAM role for CodePipeline."
  value       = aws_iam_role.codepipeline.arn
}

output "codepipeline_role_name" {
  description = "Name of the IAM role for CodePipeline."
  value       = aws_iam_role.codepipeline.name
}

output "codebuild_role_arn" {
  description = "ARN of the IAM role for CodeBuild."
  value       = aws_iam_role.codebuild.arn
}

output "codebuild_role_name" {
  description = "Name of the IAM role for CodeBuild."
  value       = aws_iam_role.codebuild.name
}

output "codedeploy_role_arn" {
  description = "ARN of the IAM role for CodeDeploy."
  value       = aws_iam_role.codedeploy.arn
}

output "codedeploy_role_name" {
  description = "Name of the IAM role for CodeDeploy."
  value       = aws_iam_role.codedeploy.name
}

output "kms_key_arn" {
  description = "ARN of the KMS key for pipeline encryption."
  value       = aws_kms_key.pipeline.arn
}

output "kms_key_id" {
  description = "ID of the KMS key for pipeline encryption."
  value       = aws_kms_key.pipeline.key_id
}

output "kms_alias_arn" {
  description = "ARN of the KMS key alias."
  value       = aws_kms_alias.pipeline.arn
}
