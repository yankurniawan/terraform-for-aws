locals {
  retail_image = "public.ecr.aws/aws-containers/retail-store-sample"

  # Settings that differ between the two Retail Store services.
  retail_services = {
    catalog = {
      cpu    = 256
      memory = 512
      env    = []
    }
    ui = {
      cpu    = 512
      memory = 1024
      env = [
        { name = "RETAIL_UI_ENDPOINTS_CATALOG", value = "http://catalog:8080" },
      ]
    }
  }
}

resource "aws_cloudwatch_log_group" "retail" {
  for_each = local.retail_services

  name              = "/ecs/${var.name}/retail-${each.key}"
  retention_in_days = 7
}

resource "aws_ecs_task_definition" "retail" {
  for_each = local.retail_services

  family                   = "retail-${each.key}"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = each.value.cpu
  memory                   = each.value.memory
  execution_role_arn       = aws_iam_role.execution.arn
  task_role_arn            = aws_iam_role.task.arn
  skip_destroy             = true

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "ARM64"
  }

  container_definitions = jsonencode([{
    name        = each.key
    image       = "${local.retail_image}-${each.key}:${var.retail_version}"
    essential   = true
    environment = each.value.env

    portMappings = [{
      name          = "http"
      containerPort = 8080
      protocol      = "tcp"
      appProtocol   = "http"
    }]

    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = aws_cloudwatch_log_group.retail[each.key].name
        awslogs-region        = var.region
        awslogs-stream-prefix = each.key
      }
    }
  }])
}

resource "aws_ecs_service" "catalog" {
  name                   = "catalog"
  cluster                = aws_ecs_cluster.main.id
  task_definition        = aws_ecs_task_definition.retail["catalog"].arn
  desired_count          = 2
  enable_execute_command = true

  # Match the cluster's default, so plans don't see a change.
  capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight            = 1
  }

  network_configuration {
    subnets         = data.aws_subnets.private.ids
    security_groups = [aws_security_group.tasks.id]
  }

  # Make this service reachable as http://catalog:8080.
  service_connect_configuration {
    enabled = true

    service {
      port_name      = "http"
      discovery_name = "catalog"

      client_alias {
        dns_name = "catalog"
        port     = 8080
      }
    }
  }

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  depends_on = [aws_ecs_cluster_capacity_providers.main]
}

resource "aws_ecs_service" "ui" {
  name                   = "ui"
  cluster                = aws_ecs_cluster.main.id
  task_definition        = aws_ecs_task_definition.retail["ui"].arn
  desired_count          = 2
  enable_execute_command = true

  # Match the cluster's default, so plans don't see a change.
  capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight            = 1
  }

  health_check_grace_period_seconds = 120

  network_configuration {
    subnets         = data.aws_subnets.private.ids
    security_groups = [aws_security_group.tasks.id]
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.ui.arn
    container_name   = "ui"
    container_port   = 8080
  }

  # A client of Service Connect: can call http://catalog:8080.
  service_connect_configuration {
    enabled = true
  }

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  depends_on = [
    aws_lb_listener.ui,
    aws_ecs_service.catalog,
    aws_ecs_cluster_capacity_providers.main,
  ]
}
