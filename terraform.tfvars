# ─────────────────────────────────────────────
# Core Project Configuration
# ─────────────────────────────────────────────
project_name = "myapp"
environment  = "prod"
aws_region   = "us-east-1"
owner        = "platform-engineering"
cost_center  = "CC-1042"

# ─────────────────────────────────────────────
# ECR Configuration
# ─────────────────────────────────────────────
ecr_repo_names           = ["api-service", "frontend", "worker"]
ecr_image_tag_mutability = "IMMUTABLE"
ecr_lifecycle_policy_count = 15

# ─────────────────────────────────────────────
# CodeBuild Configuration
# ─────────────────────────────────────────────
codebuild_compute_type    = "BUILD_GENERAL1_MEDIUM"
codebuild_image           = "aws/codebuild/standard:7.0"
codebuild_type            = "LINUX_CONTAINER"
codebuild_privileged_mode = true
buildspec_path            = "buildspec.yml"

codebuild_environment_variables = [
  {
    name  = "DOCKER_BUILDKIT"
    value = "1"
    type  = "PLAINTEXT"
  },
  {
    name  = "IMAGE_TAG"
    value = "latest"
    type  = "PLAINTEXT"
  }
]

# ─────────────────────────────────────────────
# CodeDeploy Configuration
# ─────────────────────────────────────────────
codedeploy_compute_platform  = "ECS"
codedeploy_deployment_config = "CodeDeployDefault.ECSAllAtOnce"
ecs_cluster_name             = "myapp-prod-cluster"
ecs_service_name             = "myapp-prod-api-service"

alb_listener_arns = {
  prod = "arn:aws:elasticloadbalancing:us-east-1:123456789012:listener/app/myapp-prod-alb/abc123def456/abcdef0123456789"
  test = "arn:aws:elasticloadbalancing:us-east-1:123456789012:listener/app/myapp-prod-alb/abc123def456/abcdef9876543210"
}

target_group_names = {
  blue  = "myapp-prod-tg-blue"
  green = "myapp-prod-tg-green"
}

# ─────────────────────────────────────────────
# CodePipeline Source Configuration
# ─────────────────────────────────────────────
source_provider     = "CodeStarSourceConnection"
codestar_connection_arn = "arn:aws:codestar-connections:us-east-1:123456789012:connection/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
source_repo_id      = "my-org/myapp"
source_branch       = "main"
pipeline_restart_execution_on_update = false

# ─────────────────────────────────────────────
# KMS Configuration
# ─────────────────────────────────────────────
kms_deletion_window_days = 30
