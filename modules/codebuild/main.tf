locals {
  name_prefix = "${var.project_name}-${var.environment}"

  # Standard environment variables always injected
  standard_env_vars = [
    {
      name  = "AWS_DEFAULT_REGION"
      value = var.aws_region
      type  = "PLAINTEXT"
    },
    {
      name  = "AWS_ACCOUNT_ID"
      value = var.aws_account_id
      type  = "PLAINTEXT"
    },
    {
      name  = "PROJECT_NAME"
      value = var.project_name
      type  = "PLAINTEXT"
    },
    {
      name  = "ENVIRONMENT"
      value = var.environment
      type  = "PLAINTEXT"
    },
  ]

  # Merge standard vars with caller-supplied vars; caller vars take precedence
  all_env_vars = concat(local.standard_env_vars, var.environment_variables)
}

# ─────────────────────────────────────────────
# CloudWatch Log Group for Build Logs
# ─────────────────────────────────────────────

resource "aws_cloudwatch_log_group" "codebuild" {
  name              = "/aws/codebuild/${local.name_prefix}-build"
  retention_in_days = 90
  kms_key_id        = var.kms_key_arn

  tags = merge(var.tags, {
    Name = "${local.name_prefix}-codebuild-logs"
  })
}

# ─────────────────────────────────────────────
# CodeBuild Project
# ─────────────────────────────────────────────

resource "aws_codebuild_project" "this" {
  name           = "${local.name_prefix}-build"
  description    = "CI build project for ${var.project_name} (${var.environment})"
  service_role   = var.service_role_arn
  build_timeout  = var.build_timeout
  queued_timeout = var.queued_timeout

  encryption_key = var.kms_key_arn

  # Source – pipeline will override this at runtime via source override
  source {
    type      = "CODEPIPELINE"
    buildspec = var.buildspec_path
  }

  # Artifacts stored in the shared S3 bucket
  artifacts {
    type                = "CODEPIPELINE"
    encryption_disabled = false
  }

  # Secondary artifact for imagedefinitions.json
  secondary_artifacts {
    artifact_identifier    = "imagedefinitions"
    type                   = "S3"
    location               = var.artifact_bucket_name
    path                   = "${local.name_prefix}/imagedefinitions"
    name                   = "imagedefinitions.json"
    packaging              = "NONE"
    encryption_disabled    = false
    override_artifact_name = false
  }

  cache {
    type  = "LOCAL"
    modes = ["LOCAL_DOCKER_LAYER_CACHE", "LOCAL_SOURCE_CACHE"]
  }

  environment {
    compute_type                = var.compute_type
    image                       = var.build_image
    type                        = var.build_type
    image_pull_credentials_type = "CODEBUILD"
    privileged_mode             = var.privileged_mode

    # Dynamic block so both standard and caller-supplied vars are injected cleanly
    dynamic "environment_variable" {
      for_each = local.all_env_vars
      content {
        name  = environment_variable.value.name
        value = environment_variable.value.value
        type  = environment_variable.value.type
      }
    }
  }

  logs_config {
    cloudwatch_logs {
      status     = "ENABLED"
      group_name = aws_cloudwatch_log_group.codebuild.name
      stream_name = "${local.name_prefix}-build"
    }
    s3_logs {
      status              = "ENABLED"
      location            = "${var.artifact_bucket_name}/${local.name_prefix}/build-logs"
      encryption_disabled = false
    }
  }

  tags = merge(var.tags, {
    Name = "${local.name_prefix}-build"
  })
}
