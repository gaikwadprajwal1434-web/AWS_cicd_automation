output "project_name" {
  description = "Name of the CodeBuild project."
  value       = aws_codebuild_project.this.name
}

output "project_arn" {
  description = "ARN of the CodeBuild project."
  value       = aws_codebuild_project.this.arn
}

output "project_id" {
  description = "ID of the CodeBuild project."
  value       = aws_codebuild_project.this.id
}

output "log_group_name" {
  description = "CloudWatch log group name for build logs."
  value       = aws_cloudwatch_log_group.codebuild.name
}
