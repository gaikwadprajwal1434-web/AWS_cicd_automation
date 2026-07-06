data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  name_prefix    = "${var.project_name}-${var.environment}"
  aws_account_id = data.aws_caller_identity.current.account_id
  aws_region     = data.aws_region.current.name
}

# ─────────────────────────────────────────────
# Phase 1: Artifact Bucket (placeholder ARN)
# The codepipeline module creates the real bucket,
# but IAM needs the ARN at plan time. We derive it
# deterministically using the same naming logic.
# NOTE: The random_id inside codepipeline module
# makes the final bucket name unpredictable, so we
# pass the ARN AFTER the first apply via a data source.
# For initial bootstrap, a wildcard scoped to the
# project prefix is used in the IAM policy.
# ─────────────────────────────────────────────

# ─────────────────────────────────────────────
# Module: IAM
# Creates KMS key + IAM roles for all services.
# Must come before ECR (needs KMS ARN) and before
# codepipeline (needs bucket ARN).
# We pass a wildcard-scoped bucket ARN on first
# apply; tighten it post-bootstrap by providing
# the actual bucket ARN.
# ─────────────────────────────────────────────

module "iam" {
  source = "./modules/iam"

  project_name   = var.project_name
  environment    = var.environment
  aws_region     = local.aws_region
  aws_account_id = local.aws_account_id

  # On initial apply the bucket does not exist yet.
  # We scope the policy to the project prefix so
  # CodeBuild and CodePipeline can access the bucket
  # as soon as codepipeline module creates it.
  artifact_bucket_arn = "arn:aws:s3:::${local.name_prefix}-pipeline-artifacts*"

  ecr_repository_arns      = module.ecr.repository_arns_list
  kms_deletion_window_days = var.kms_deletion_window_days

  tags = {
    Module = "iam"
  }

  # ECR module must be created first so its ARNs exist
  depends_on = [module.ecr]
}

# ─────────────────────────────────────────────
# Module: ECR
# Creates repositories with KMS encryption.
# KMS key from IAM module is passed in.
# ─────────────────────────────────────────────

module "ecr" {
  source = "./modules/ecr"

  project_name         = var.project_name
  environment          = var.environment
  repo_names           = var.ecr_repo_names
  image_tag_mutability = var.ecr_image_tag_mutability
  kms_key_arn          = module.iam.kms_key_arn
  lifecycle_policy_count = var.ecr_lifecycle_policy_count

  tags = {
    Module = "ecr"
  }

  # KMS key must exist before repositories
  depends_on = [module.iam]
}

# ─────────────────────────────────────────────
# Module: CodePipeline
# Creates S3 artifact bucket + the pipeline itself.
# Must come before CodeBuild so we can pass the
# bucket name, and before CodeDeploy for ordering.
# ─────────────────────────────────────────────

module "codepipeline" {
  source = "./modules/codepipeline"

  project_name   = var.project_name
  environment    = var.environment
  aws_region     = local.aws_region

  pipeline_role_arn = module.iam.codepipeline_role_arn
  kms_key_arn       = module.iam.kms_key_arn

  source_provider             = var.source_provider
  codestar_connection_arn     = var.codestar_connection_arn
  source_repo_id              = var.source_repo_id
  source_branch               = var.source_branch
  restart_execution_on_update = var.pipeline_restart_execution_on_update

  codebuild_project_name           = module.codebuild.project_name
  codedeploy_app_name              = module.codedeploy.app_name
  codedeploy_deployment_group_name = module.codedeploy.deployment_group_name

  tags = {
    Module = "codepipeline"
  }

  depends_on = [module.iam, module.codebuild, module.codedeploy]
}

# ─────────────────────────────────────────────
# Module: CodeBuild
# Build project that pushes images to ECR.
# Receives ECR URLs and artifact bucket name.
# ─────────────────────────────────────────────

module "codebuild" {
  source = "./modules/codebuild"

  project_name   = var.project_name
  environment    = var.environment
  aws_region     = local.aws_region
  aws_account_id = local.aws_account_id

  service_role_arn     = module.iam.codebuild_role_arn
  kms_key_arn          = module.iam.kms_key_arn
  artifact_bucket_name = module.codepipeline.artifact_bucket_name

  compute_type      = var.codebuild_compute_type
  build_image       = var.codebuild_image
  build_type        = var.codebuild_type
  privileged_mode   = var.codebuild_privileged_mode
  buildspec_path    = var.buildspec_path
  build_timeout     = 60
  queued_timeout    = 480

  ecr_repository_urls   = module.ecr.repository_urls
  environment_variables = var.codebuild_environment_variables

  tags = {
    Module = "codebuild"
  }

  depends_on = [module.iam, module.ecr, module.codepipeline]
}

# ─────────────────────────────────────────────
# Module: CodeDeploy
# ECS Blue/Green deployment application and group.
# ─────────────────────────────────────────────

module "codedeploy" {
  source = "./modules/codedeploy"

  project_name   = var.project_name
  environment    = var.environment

  service_role_arn       = module.iam.codedeploy_role_arn
  compute_platform       = var.codedeploy_compute_platform
  deployment_config_name = var.codedeploy_deployment_config

  ecs_cluster_name   = var.ecs_cluster_name
  ecs_service_name   = var.ecs_service_name
  alb_listener_arns  = var.alb_listener_arns
  target_group_names = var.target_group_names

  auto_rollback_enabled         = true
  auto_rollback_events          = ["DEPLOYMENT_FAILURE", "DEPLOYMENT_STOP_ON_ALARM"]
  termination_wait_time_minutes = 5

  tags = {
    Module = "codedeploy"
  }

  depends_on = [module.iam]
}
