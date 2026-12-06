locals {
  network_path = "/tfaws/${var.environment}/network"
}

# Read what the network stack published. No access to its state is needed.
data "aws_ssm_parameter" "vpc_id" {
  name = "${local.network_path}/vpc_id"
}

data "aws_ssm_parameter" "private_subnet_ids" {
  name = "${local.network_path}/private_subnet_ids"
}

data "aws_vpc" "this" {
  id = data.aws_ssm_parameter.vpc_id.insecure_value
}

locals {
  private_subnet_ids = split(
    ",", data.aws_ssm_parameter.private_subnet_ids.insecure_value
  )
}

resource "aws_security_group" "app" {
  name        = "tfaws-${var.environment}-app"
  description = "Application tasks"
  vpc_id      = data.aws_vpc.this.id
}

resource "aws_vpc_security_group_ingress_rule" "app_from_vpc" {
  security_group_id = aws_security_group.app.id
  description       = "Application port from inside the VPC"
  ip_protocol       = "tcp"
  from_port         = 8080
  to_port           = 8080
  cidr_ipv4         = data.aws_vpc.this.cidr_block
}

resource "aws_vpc_security_group_egress_rule" "app_all" {
  security_group_id = aws_security_group.app.id
  description       = "All outbound traffic"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_ssm_parameter" "log_level" {
  name  = "/tfaws/${var.environment}/app/log_level"
  type  = "String"
  value = var.log_level
}
