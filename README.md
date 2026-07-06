# Production-Grade AWS CI/CD Pipeline — Terraform

A fully modular, production-ready Terraform configuration that provisions a complete CI/CD pipeline on AWS using **CodePipeline**, **CodeBuild**, **CodeDeploy (ECS Blue/Green)**, and **Amazon ECR**.

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                        AWS CodePipeline                          │
│                                                                   │
│  ┌──────────┐    ┌──────────────┐    ┌──────────────────────┐   │
│  │  Source  │───▶│    Build     │───▶│       Deploy         │   │
│  │          │    │              │    │                      │   │
│  │ GitHub / │    │ CodeBuild    │    │ CodeDeploy ECS       │   │
│  │CodeCommit│    │ Docker Build │    │ Blue/Green           │   │
│  │          │    │ + ECR Push   │    │                      │   │
│  └──────────┘    └──────────────┘    └──────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
         │                │                       │
         ▼                ▼                       ▼
  CodeStar         Amazon ECR              ECS Cluster
  Connection       (KMS encrypted,    (Blue/Green via ALB
  (GitHub/BB)      scan on push)       target group swap)

Supporting Infrastructure
──────────────────────────
  • KMS Key          – Artifact & ECR encryption at rest
  • S3 Bucket        – Pipeline artifact store (KMS, versioned, TLS enforced)
  • IAM Roles        – Least-privilege roles for Pipeline, Build, Deploy
  • CloudWatch Logs  – Build logs retained 90 days
  • EventBridge Rule – Pipeline state-change notifications
```

### Data Flow

1. A push to the configured branch triggers the **Source** stage via CodeStar Connection.
2. The **Build** stage checks out the code, runs `buildspec.yml`, builds and tags the Docker image, pushes it to ECR, and produces `imagedefinitions.json`, `taskdef.json`, and `appspec.yaml` as build artifacts.
3. The **Deploy** stage passes those artifacts to CodeDeploy which performs an ECS Blue/Green deployment by swapping ALB target group weights. On failure the deployment auto-rolls back.

---

## Prerequisites

| Requirement | Minimum Version |
|---|---|
| [Terraform](https://developer.hashicorp.com/terraform/downloads) | `>= 1.5.0` |
| [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html) | `>= 2.x` |
| AWS credentials | IAM user/role with permissions to manage CodePipeline, CodeBuild, CodeDeploy, ECR, S3, IAM, KMS |
| ECS Cluster & Service | Pre-existing ECS cluster and service for the deploy target |
| ALB + Target Groups | Two target groups (blue/green) and two listeners (prod/test) already created |
| CodeStar Connection | A **connected** (not pending) AWS CodeStar Connection to your GitHub/Bitbucket org |

---

## Directory Layout

```
.
├── main.tf                  # Root orchestration — calls all modules
├── variables.tf             # Strongly-typed root variable declarations
├── outputs.tf               # Root-level outputs from all modules
├── provider.tf              # AWS provider + version constraints
├── terraform.tfvars         # Environment-specific values (DO NOT commit secrets)
└── modules/
    ├── iam/                 # KMS key + IAM roles for Pipeline, Build, Deploy
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── ecr/                 # ECR repositories with scanning, KMS, lifecycle policies
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── codebuild/           # CodeBuild project, CloudWatch logs, env var injection
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── codedeploy/          # CodeDeploy app + ECS Blue/Green deployment group
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── codepipeline/        # S3 artifact bucket + 3-stage CodePipeline
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

---

## Input Variables

### Core

| Variable | Type | Description | Default |
|---|---|---|---|
| `project_name` | `string` | Project name. Used as a prefix for all resources. Must be lowercase alphanumeric + hyphens. | — |
| `environment` | `string` | Deployment environment: `dev`, `staging`, or `prod`. | — |
| `aws_region` | `string` | AWS region for all resources. | `us-east-1` |
| `owner` | `string` | Team/individual responsible. Used in resource tags. | — |
| `cost_center` | `string` | Billing cost center code. Used in resource tags. | — |

### ECR

| Variable | Type | Description | Default |
|---|---|---|---|
| `ecr_repo_names` | `list(string)` | Short names for ECR repositories (e.g. `["api", "worker"]`). | — |
| `ecr_image_tag_mutability` | `string` | `IMMUTABLE` (recommended) or `MUTABLE`. | `IMMUTABLE` |
| `ecr_lifecycle_policy_count` | `number` | Max number of tagged/untagged images to retain. | `10` |

### CodeBuild

| Variable | Type | Description | Default |
|---|---|---|---|
| `codebuild_compute_type` | `string` | Compute size (e.g. `BUILD_GENERAL1_MEDIUM`). | `BUILD_GENERAL1_MEDIUM` |
| `codebuild_image` | `string` | Build environment Docker image. | `aws/codebuild/standard:7.0` |
| `codebuild_type` | `string` | Environment type (`LINUX_CONTAINER`, `ARM_CONTAINER`). | `LINUX_CONTAINER` |
| `codebuild_privileged_mode` | `bool` | Enable Docker-in-Docker (required for image builds). | `true` |
| `buildspec_path` | `string` | Path to buildspec file within source repo. | `buildspec.yml` |
| `codebuild_environment_variables` | `list(object)` | Extra env vars: `{name, value, type}`. | `[]` |

### CodeDeploy

| Variable | Type | Description | Default |
|---|---|---|---|
| `codedeploy_compute_platform` | `string` | `ECS`, `Lambda`, or `Server`. | `ECS` |
| `codedeploy_deployment_config` | `string` | Deployment configuration name. | `CodeDeployDefault.ECSAllAtOnce` |
| `ecs_cluster_name` | `string` | Target ECS cluster name. | — |
| `ecs_service_name` | `string` | Target ECS service name. | — |
| `alb_listener_arns` | `object` | `{prod: "arn:...", test: "arn:..."}` | — |
| `target_group_names` | `object` | `{blue: "name", green: "name"}` | — |

### CodePipeline / Source

| Variable | Type | Description | Default |
|---|---|---|---|
| `source_provider` | `string` | `CodeStarSourceConnection` or `CodeCommit`. | `CodeStarSourceConnection` |
| `codestar_connection_arn` | `string` | ARN of the CodeStar Connection. | `""` |
| `source_repo_id` | `string` | `owner/repo` for GitHub; repo name for CodeCommit. | — |
| `source_branch` | `string` | Branch to track. | `main` |
| `pipeline_restart_execution_on_update` | `bool` | Restart in-progress runs on pipeline update. | `false` |

### KMS

| Variable | Type | Description | Default |
|---|---|---|---|
| `kms_deletion_window_days` | `number` | Key deletion waiting period (7–30 days). | `30` |

---

## Outputs

| Output | Description |
|---|---|
| `ecr_repository_urls` | Map of repo name → ECR URL |
| `ecr_repository_arns` | Map of repo name → ECR ARN |
| `codebuild_project_name` | Name of the CodeBuild project |
| `codebuild_project_arn` | ARN of the CodeBuild project |
| `codedeploy_app_name` | Name of the CodeDeploy application |
| `codedeploy_deployment_group_name` | Name of the CodeDeploy deployment group |
| `codepipeline_name` | Name of the pipeline |
| `codepipeline_arn` | ARN of the pipeline |
| `artifact_bucket_name` | S3 artifact bucket name |
| `artifact_bucket_arn` | S3 artifact bucket ARN |
| `kms_key_arn` | KMS key ARN |
| `codepipeline_role_arn` | IAM role ARN for CodePipeline |
| `codebuild_role_arn` | IAM role ARN for CodeBuild |
| `codedeploy_role_arn` | IAM role ARN for CodeDeploy |

---

## Step-by-Step Deployment

### 1. Clone and configure

```bash
git clone <your-repo>
cd <your-repo>
```

Edit `terraform.tfvars` with your real values — at minimum replace:
- `codestar_connection_arn` with an existing **Connected** CodeStar connection ARN
- `ecs_cluster_name` / `ecs_service_name` with your real ECS resources
- `alb_listener_arns` and `target_group_names` with your ALB resources
- `source_repo_id` with your GitHub `owner/repo`

### 2. Initialise Terraform

```bash
terraform init
```

To use remote state (recommended for teams), uncomment the `backend "s3"` block in `provider.tf` and create the state bucket and DynamoDB table first.

### 3. Validate and review the plan

```bash
terraform validate
terraform plan -out=tfplan
```

Review the plan carefully. Verify IAM policies, KMS key configuration, and ECR repository names.

### 4. Apply

```bash
terraform apply tfplan
```

Terraform creates resources in dependency order:
1. KMS key and IAM roles (`iam` module)
2. ECR repositories (`ecr` module)
3. S3 artifact bucket and CodePipeline skeleton (`codepipeline` module)
4. CodeBuild project (`codebuild` module)
5. CodeDeploy application and deployment group (`codedeploy` module)

### 5. Activate the CodeStar Connection (if new)

If you created the CodeStar connection via Terraform or the console for the first time, it starts in **Pending** state. Navigate to:

> AWS Console → Developer Tools → Settings → Connections

Select the connection and click **Update pending connection** to complete the OAuth handshake with GitHub/Bitbucket.

### 6. Trigger the first pipeline run

Push a commit to the tracked branch (default: `main`) or manually release a change:

```bash
aws codepipeline start-pipeline-execution --name <pipeline-name>
```

### 7. Monitor the deployment

```bash
# Watch pipeline stages
aws codepipeline get-pipeline-state --name <pipeline-name>

# Stream CodeBuild logs
aws logs tail /aws/codebuild/<project-name> --follow

# Check CodeDeploy deployment
aws deploy list-deployments --application-name <app-name> \
  --deployment-group-name <group-name>
```

---

## Required buildspec.yml

Your repository must contain a `buildspec.yml` that produces three artifacts consumed by the Deploy stage:

```yaml
version: 0.2

phases:
  pre_build:
    commands:
      - aws ecr get-login-password --region $AWS_DEFAULT_REGION | docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_DEFAULT_REGION.amazonaws.com
      - IMAGE_URI=$AWS_ACCOUNT_ID.dkr.ecr.$AWS_DEFAULT_REGION.amazonaws.com/$PROJECT_NAME-$ENVIRONMENT-api-service
      - COMMIT_HASH=$(echo $CODEBUILD_RESOLVED_SOURCE_VERSION | cut -c 1-8)
      - IMAGE_TAG=${COMMIT_HASH:=latest}

  build:
    commands:
      - docker build -t $IMAGE_URI:$IMAGE_TAG -t $IMAGE_URI:latest .

  post_build:
    commands:
      - docker push $IMAGE_URI:$IMAGE_TAG
      - docker push $IMAGE_URI:latest
      - printf '[{"name":"app","imageUri":"%s"}]' "$IMAGE_URI:$IMAGE_TAG" > imagedefinitions.json
      - sed -i "s|<IMAGE_URI>|$IMAGE_URI:$IMAGE_TAG|g" taskdef.json

artifacts:
  files:
    - imagedefinitions.json
    - taskdef.json
    - appspec.yaml
```

---

## Security Considerations

- **KMS key rotation** is enabled by default (`enable_key_rotation = true`).
- **ECR image scanning** is enabled on every push; review findings in the ECR console.
- **S3 bucket** blocks all public access and enforces TLS via bucket policy.
- **IAM roles** follow least privilege — `Resource: "*"` is only used where AWS requires it (`ecr:GetAuthorizationToken`).
- **ECR image tags** are immutable in production to prevent tag overwriting.
- Never commit `terraform.tfvars` to source control if it contains sensitive ARNs. Use environment variables or AWS Secrets Manager for secrets.

---

## Destroying the Infrastructure

```bash
terraform destroy
```

> **Warning:** This will delete all ECR repositories and their images, the S3 artifact bucket, and all pipeline resources. The S3 bucket has `force_destroy = false` — empty it manually before destroying, or change the flag.

---

## License

MIT
