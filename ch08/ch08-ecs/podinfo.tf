resource "aws_cloudwatch_log_group" "podinfo" {
  name              = "/ecs/${var.name}/podinfo"
  retention_in_days = 7
}

resource "aws_ecs_task_definition" "podinfo" {
  family                   = "podinfo"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512
  execution_role_arn       = aws_iam_role.execution.arn
  task_role_arn            = aws_iam_role.task.arn
  skip_destroy             = true

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "ARM64"
  }

  container_definitions = jsonencode([{
    name      = "podinfo"
    image     = var.podinfo_image
    essential = true

    portMappings = [{
      name          = "http"
      containerPort = 9898
      protocol      = "tcp"
    }]

    environment = [
      { name = "PODINFO_UI_MESSAGE", value = "Hello from ECS on Fargate" },
    ]

    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = aws_cloudwatch_log_group.podinfo.name
        awslogs-region        = var.region
        awslogs-stream-prefix = "podinfo"
      }
    }
  }])
}

resource "aws_ecs_service" "podinfo" {
  name                   = "podinfo"
  cluster                = aws_ecs_cluster.main.id
  task_definition        = aws_ecs_task_definition.podinfo.arn
  desired_count          = 1
  enable_execute_command = true

  # Match the cluster's default, so plans don't see a change.
  capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight            = 1
  }

  network_configuration {
    subnets          = data.aws_subnets.private.ids
    security_groups  = [aws_security_group.tasks.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.podinfo.arn
    container_name   = "podinfo"
    container_port   = 9898
  }

  # Roll back automatically if new tasks never become healthy.
  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  lifecycle {
    # Application Auto Scaling owns the number of tasks.
    ignore_changes = [desired_count]
  }

  depends_on = [
    aws_lb_listener.podinfo,
    aws_ecs_cluster_capacity_providers.main,
  ]
}

resource "aws_appautoscaling_target" "podinfo" {
  service_namespace = "ecs"
  resource_id = join("/", [
    "service", aws_ecs_cluster.main.name, aws_ecs_service.podinfo.name,
  ])
  scalable_dimension = "ecs:service:DesiredCount"
  min_capacity       = 1
  max_capacity       = 4
}

resource "aws_appautoscaling_policy" "podinfo_cpu" {
  name               = "cpu-target"
  service_namespace  = aws_appautoscaling_target.podinfo.service_namespace
  resource_id        = aws_appautoscaling_target.podinfo.resource_id
  scalable_dimension = aws_appautoscaling_target.podinfo.scalable_dimension
  policy_type        = "TargetTrackingScaling"

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }

    target_value = 60
  }
}
