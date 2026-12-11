# A small stack to practise drift on. Everything here is free.

resource "aws_vpc" "this" {
  cidr_block = "10.20.0.0/16"

  tags = {
    Name = var.name
  }
}

resource "aws_security_group" "web" {
  name        = "${var.name}-web"
  description = "HTTPS from anywhere"
  vpc_id      = aws_vpc.this.id
}

resource "aws_vpc_security_group_ingress_rule" "https" {
  security_group_id = aws_security_group.web.id
  description       = "HTTPS"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_cloudwatch_log_group" "app" {
  name              = "/${var.name}/app"
  retention_in_days = 30
}

resource "aws_ssm_parameter" "log_level" {
  name  = "/${var.name}/log-level"
  type  = "String"
  value = "info"
}
