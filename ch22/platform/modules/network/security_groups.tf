# Three tiers, each accepting traffic only from the tier in front of it:
# internet -> alb -> app -> data.

resource "aws_security_group" "alb" {
  name        = "${var.name}-alb"
  description = "Load balancer"
  vpc_id      = aws_vpc.this.id
}

resource "aws_security_group" "app" {
  name        = "${var.name}-app"
  description = "Application tasks"
  vpc_id      = aws_vpc.this.id
}

resource "aws_security_group" "data" {
  name        = "${var.name}-data"
  description = "Databases and caches"
  vpc_id      = aws_vpc.this.id
}

resource "aws_vpc_security_group_ingress_rule" "alb_from_internet" {
  for_each = toset(["80", "443"])

  security_group_id = aws_security_group.alb.id
  description       = "Port ${each.key} from the internet"
  ip_protocol       = "tcp"
  from_port         = tonumber(each.key)
  to_port           = tonumber(each.key)
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id            = aws_security_group.alb.id
  description                  = "To the application"
  ip_protocol                  = "tcp"
  from_port                    = var.app_port
  to_port                      = var.app_port
  referenced_security_group_id = aws_security_group.app.id
}

# Tasks accept traffic from the load balancer, and from each other,
# for ECS Service Connect.
resource "aws_vpc_security_group_ingress_rule" "app" {
  for_each = {
    alb = aws_security_group.alb.id
    app = aws_security_group.app.id
  }

  security_group_id            = aws_security_group.app.id
  description                  = "Application port from ${each.key}"
  ip_protocol                  = "tcp"
  from_port                    = var.app_port
  to_port                      = var.app_port
  referenced_security_group_id = each.value
}

# Tasks pull images and call AWS APIs, so they need outbound access.
resource "aws_vpc_security_group_egress_rule" "app_all" {
  security_group_id = aws_security_group.app.id
  description       = "All outbound traffic"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "data_from_app" {
  for_each = {
    postgres = [5432, 5432]
    valkey   = [6379, 6380]
  }

  security_group_id            = aws_security_group.data.id
  description                  = "${each.key} from the application"
  ip_protocol                  = "tcp"
  from_port                    = each.value[0]
  to_port                      = each.value[1]
  referenced_security_group_id = aws_security_group.app.id
}
