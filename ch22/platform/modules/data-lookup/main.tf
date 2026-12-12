# Reads the contract a data stack published.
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
  description = "SSM path the data stack published to."
  type        = string
}

data "aws_ssm_parameters_by_path" "data" {
  path = var.parameter_path
}

locals {
  values = zipmap(
    [for n in data.aws_ssm_parameters_by_path.data.names : basename(n)],
    nonsensitive(data.aws_ssm_parameters_by_path.data.values),
  )
}

output "orders" {
  description = "Orders database: endpoint, port, database and secret ARN."
  value = {
    endpoint   = local.values["orders_endpoint"]
    port       = tonumber(local.values["orders_port"])
    database   = local.values["orders_database"]
    secret_arn = local.values["orders_secret_arn"]
  }
}

output "carts" {
  description = "Carts table: name and ARN."
  value = {
    table_name = local.values["carts_table_name"]
    table_arn  = local.values["carts_table_arn"]
  }
}

output "checkout" {
  description = "Checkout cache: address and port."
  value = {
    endpoint = local.values["checkout_endpoint"]
    port     = tonumber(local.values["checkout_port"])
  }
}
