# One Retail Store service on ECS Fargate: its task definition, roles,
# logs, service and autoscaling. Used once per service by retail-app.
terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}

data "aws_region" "current" {}

locals {
  full_name = "${var.platform.name_prefix}-${var.name}"

  execution_policy_arn = join("", [
    "arn:aws:iam::aws:policy/service-role/",
    "AmazonECSTaskExecutionRolePolicy",
  ])
}

resource "aws_cloudwatch_log_group" "this" {
  name              = "/ecs/${var.platform.name_prefix}/${var.name}"
  retention_in_days = var.platform.log_retention_days
}

# ----- Execution role: used by ECS to pull the image, write logs and
#       fetch secrets before the container starts.

data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "ecs_tasks_trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }

    # Only ECS tasks in this account, as in Chapter 8.
    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

resource "aws_iam_role" "execution" {
  name               = "${local.full_name}-execution"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_trust.json
}

resource "aws_iam_role_policy_attachment" "execution" {
  role       = aws_iam_role.execution.name
  policy_arn = local.execution_policy_arn
}

data "aws_iam_policy_document" "secrets" {
  count = length(var.secret_arns) > 0 ? 1 : 0

  statement {
    actions   = ["secretsmanager:GetSecretValue"]
    resources = var.secret_arns
  }
}

resource "aws_iam_role_policy" "secrets" {
  count = length(var.secret_arns) > 0 ? 1 : 0

  name   = "read-secrets"
  role   = aws_iam_role.execution.id
  policy = data.aws_iam_policy_document.secrets[0].json
}

# ----- Task role: what the application itself may call.

resource "aws_iam_role" "task" {
  name               = "${local.full_name}-task"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_trust.json
}

resource "aws_iam_role_policy" "task" {
  count = var.task_policy_json == null ? 0 : 1

  name   = "application"
  role   = aws_iam_role.task.id
  policy = var.task_policy_json
}

# ----- Task definition and service

resource "aws_ecs_task_definition" "this" {
  family                   = local.full_name
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = aws_iam_role.execution.arn
  task_role_arn            = aws_iam_role.task.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "ARM64"
  }

  container_definitions = jsonencode([{
    name      = var.name
    image     = var.image
    essential = true

    environment = [
      for k, v in var.environment : { name = k, value = v }
    ]
    secrets = [
      for k, v in var.secrets : { name = k, valueFrom = v }
    ]

    portMappings = [{
      name          = "http"
      containerPort = var.port
      protocol      = "tcp"
      appProtocol   = "http"
    }]

    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = aws_cloudwatch_log_group.this.name
        awslogs-region        = data.aws_region.current.region
        awslogs-stream-prefix = var.name
      }
    }
  }])
}

resource "aws_ecs_service" "this" {
  name            = var.name
  cluster         = var.platform.cluster_arn
  task_definition = aws_ecs_task_definition.this.arn
  desired_count   = var.platform.scaling.min

  # Tasks carry the same tags as everything else, for cost reports.
  propagate_tags          = "SERVICE"
  enable_ecs_managed_tags = true

  capacity_provider_strategy {
    capacity_provider = var.platform.spot ? "FARGATE_SPOT" : "FARGATE"
    weight            = 1
  }

  network_configuration {
    subnets         = var.platform.subnet_ids
    security_groups = var.platform.security_group_ids
  }

  dynamic "load_balancer" {
    for_each = var.target_group_arn == null ? [] : [var.target_group_arn]

    content {
      target_group_arn = load_balancer.value
      container_name   = var.name
      container_port   = var.port
    }
  }

  health_check_grace_period_seconds = var.target_group_arn == null ? null : 120

  # Publish http://<name>:<port> to the other services, unless this is
  # a client only, like the UI.
  service_connect_configuration {
    enabled = true

    dynamic "service" {
      for_each = var.publish ? [1] : []

      content {
        port_name      = "http"
        discovery_name = var.name

        client_alias {
          dns_name = var.name
          port     = var.port
        }
      }
    }
  }

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  # Autoscaling owns the running count once the service exists.
  lifecycle {
    ignore_changes = [desired_count]
  }
}

# ----- Autoscaling on CPU

resource "aws_appautoscaling_target" "this" {
  service_namespace = "ecs"
  resource_id = join("/", [
    "service", var.platform.cluster_name, aws_ecs_service.this.name,
  ])
  scalable_dimension = "ecs:service:DesiredCount"
  min_capacity       = var.platform.scaling.min
  max_capacity       = var.platform.scaling.max
}

resource "aws_appautoscaling_policy" "cpu" {
  name               = "${local.full_name}-cpu"
  policy_type        = "TargetTrackingScaling"
  service_namespace  = aws_appautoscaling_target.this.service_namespace
  resource_id        = aws_appautoscaling_target.this.resource_id
  scalable_dimension = aws_appautoscaling_target.this.scalable_dimension

  target_tracking_scaling_policy_configuration {
    target_value = 60

    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
  }
}
