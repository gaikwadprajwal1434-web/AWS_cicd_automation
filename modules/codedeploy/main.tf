locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

# ─────────────────────────────────────────────
# CodeDeploy Application
# ─────────────────────────────────────────────

resource "aws_codedeploy_app" "this" {
  name             = "${local.name_prefix}-app"
  compute_platform = var.compute_platform

  tags = merge(var.tags, {
    Name = "${local.name_prefix}-app"
  })
}

# ─────────────────────────────────────────────
# CodeDeploy Deployment Group (ECS Blue/Green)
# ─────────────────────────────────────────────

resource "aws_codedeploy_deployment_group" "this" {
  app_name               = aws_codedeploy_app.this.name
  deployment_group_name  = "${local.name_prefix}-deployment-group"
  deployment_config_name = var.deployment_config_name
  service_role_arn       = var.service_role_arn

  deployment_style {
    deployment_option = "WITH_TRAFFIC_CONTROL"
    deployment_type   = "BLUE_GREEN"
  }

  # ECS service binding
  ecs_service {
    cluster_name = var.ecs_cluster_name
    service_name = var.ecs_service_name
  }

  # Blue/green deployment settings
  blue_green_deployment_config {
    deployment_ready_option {
      action_on_timeout = "CONTINUE_DEPLOYMENT"
    }

    terminate_blue_instances_on_deployment_success {
      action                           = "TERMINATE"
      termination_wait_time_in_minutes = var.termination_wait_time_minutes
    }
  }

  # ALB load balancer configuration for traffic shifting
  load_balancer_info {
    target_group_pair_info {
      prod_traffic_route {
        listener_arns = [var.alb_listener_arns.prod]
      }

      test_traffic_route {
        listener_arns = [var.alb_listener_arns.test]
      }

      target_group {
        name = var.target_group_names.blue
      }

      target_group {
        name = var.target_group_names.green
      }
    }
  }

  # Auto-rollback on failure
  auto_rollback_configuration {
    enabled = var.auto_rollback_enabled
    events  = var.auto_rollback_events
  }

  tags = merge(var.tags, {
    Name = "${local.name_prefix}-deployment-group"
  })
}
