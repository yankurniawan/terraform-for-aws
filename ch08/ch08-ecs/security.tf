resource "aws_security_group" "alb" {
  name        = "${var.name}-ecs-alb"
  description = "Load balancer for ECS services"
  vpc_id      = data.aws_vpc.main.id
}

resource "aws_security_group" "tasks" {
  name        = "${var.name}-ecs-tasks"
  description = "ECS tasks"
  vpc_id      = data.aws_vpc.main.id
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  for_each = toset(["80", "8080"])

  security_group_id = aws_security_group.alb.id
  description       = "HTTP from the internet"
  ip_protocol       = "tcp"
  from_port         = tonumber(each.value)
  to_port           = tonumber(each.value)
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "alb_to_tasks" {
  security_group_id            = aws_security_group.alb.id
  description                  = "Forward to ECS tasks"
  ip_protocol                  = "-1"
  referenced_security_group_id = aws_security_group.tasks.id
}

resource "aws_vpc_security_group_ingress_rule" "tasks_from_alb" {
  security_group_id            = aws_security_group.tasks.id
  description                  = "Traffic from the load balancer"
  ip_protocol                  = "-1"
  referenced_security_group_id = aws_security_group.alb.id
}

resource "aws_vpc_security_group_ingress_rule" "tasks_from_tasks" {
  security_group_id            = aws_security_group.tasks.id
  description                  = "Service-to-service traffic"
  ip_protocol                  = "-1"
  referenced_security_group_id = aws_security_group.tasks.id
}

resource "aws_vpc_security_group_egress_rule" "tasks_all" {
  security_group_id = aws_security_group.tasks.id
  description       = "Image pulls, AWS APIs and other services"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}
