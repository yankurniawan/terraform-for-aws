# Reads the contract a network stack published, so other stacks don't
# need access to its state. Changes here are changes to the contract.
terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}

variable "parameter_path" {
  description = "SSM path the network stack published to."
  type        = string
}

data "aws_ssm_parameters_by_path" "network" {
  path = var.parameter_path
}

locals {
  # The provider marks every value sensitive, in case some are
  # SecureStrings. These are plain IDs, published as String.
  values = zipmap(
    [for n in data.aws_ssm_parameters_by_path.network.names : basename(n)],
    nonsensitive(data.aws_ssm_parameters_by_path.network.values),
  )
}

output "vpc_id" {
  description = "ID of the VPC."
  value       = local.values["vpc_id"]
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = split(",", local.values["public_subnet_ids"])
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = split(",", local.values["private_subnet_ids"])
}

output "database_subnet_ids" {
  description = "IDs of the database subnets."
  value       = split(",", local.values["database_subnet_ids"])
}

output "security_group_ids" {
  description = "Security groups for each tier: alb, app and data."
  value = {
    alb  = local.values["alb_sg_id"]
    app  = local.values["app_sg_id"]
    data = local.values["data_sg_id"]
  }
}
