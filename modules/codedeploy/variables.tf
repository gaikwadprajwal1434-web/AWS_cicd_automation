variable "project_name" {
  description = "Project name used in resource naming."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "service_role_arn" {
  description = "ARN of the IAM role for CodeDeploy to assume."
  type        = string
}

variable "compute_platform" {
  description = "Compute platform for the CodeDeploy application (ECS, Lambda, or Server)."
  type        = string
  default     = "ECS"
}

variable "deployment_config_name" {
  description = "Deployment configuration name."
  type        = string
  default     = "CodeDeployDefault.ECSAllAtOnce"
}

variable "ecs_cluster_name" {
  description = "ECS cluster name for the deployment group."
  type        = string
}

variable "ecs_service_name" {
  description = "ECS service name for the deployment group."
  type        = string
}

variable "alb_listener_arns" {
  description = "ALB listener ARNs for production and test traffic."
  type = object({
    prod = string
    test = string
  })
}

variable "target_group_names" {
  description = "ALB target group names for blue and green environments."
  type = object({
    blue  = string
    green = string
  })
}

variable "auto_rollback_enabled" {
  description = "Enable automatic rollback on deployment failure."
  type        = bool
  default     = true
}

variable "auto_rollback_events" {
  description = "Events that trigger automatic rollback."
  type        = list(string)
  default     = ["DEPLOYMENT_FAILURE", "DEPLOYMENT_STOP_ON_ALARM"]
}

variable "termination_wait_time_minutes" {
  description = "Minutes to wait before terminating the original task set after deployment succeeds."
  type        = number
  default     = 5
}

variable "tags" {
  description = "Additional tags."
  type        = map(string)
  default     = {}
}
