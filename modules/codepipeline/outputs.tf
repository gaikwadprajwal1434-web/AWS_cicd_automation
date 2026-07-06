output "pipeline_name" {
  description = "Name of the CodePipeline pipeline."
  value       = aws_codepipeline.this.name
}

output "pipeline_arn" {
  description = "ARN of the CodePipeline pipeline."
  value       = aws_codepipeline.this.arn
}

output "pipeline_id" {
  description = "ID of the CodePipeline pipeline."
  value       = aws_codepipeline.this.id
}

output "artifact_bucket_name" {
  description = "Name of the S3 artifact bucket."
  value       = aws_s3_bucket.artifacts.bucket
}

output "artifact_bucket_arn" {
  description = "ARN of the S3 artifact bucket."
  value       = aws_s3_bucket.artifacts.arn
}

output "artifact_bucket_id" {
  description = "ID of the S3 artifact bucket."
  value       = aws_s3_bucket.artifacts.id
}

output "pipeline_event_rule_arn" {
  description = "ARN of the CloudWatch Event rule for pipeline state changes."
  value       = aws_cloudwatch_event_rule.pipeline_state.arn
}
