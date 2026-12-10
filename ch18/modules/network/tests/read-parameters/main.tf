# Reads the network's published parameters, as a consuming stack would.
terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}

variable "parameter_path" {
  description = "SSM path the network published its IDs under."
  type        = string
}

data "aws_ssm_parameter" "vpc_id" {
  name = "${var.parameter_path}/vpc_id"
}

data "aws_ssm_parameter" "private_subnet_ids" {
  name = "${var.parameter_path}/private_subnet_ids"
}

output "vpc_id" {
  description = "The published VPC ID."
  value       = data.aws_ssm_parameter.vpc_id.insecure_value
}

output "private_subnet_ids" {
  description = "The published private subnet IDs."
  value = split(
    ",", data.aws_ssm_parameter.private_subnet_ids.insecure_value
  )
}
