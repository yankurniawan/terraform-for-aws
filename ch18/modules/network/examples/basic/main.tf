# The smallest working use of the module. Terratest deploys this.
terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.24"
    }
  }
}

variable "region" {
  description = "AWS region to deploy the example into."
  type        = string
  default     = "ap-southeast-2"
}

variable "name" {
  description = "Name for the network; tests set a unique one."
  type        = string
  default     = "tfaws-example"
}

provider "aws" {
  region = var.region
}

module "network" {
  source = "../.."

  name           = var.name
  cidr_block     = "10.198.0.0/16"
  parameter_path = "/tfaws/${var.name}/network"
}

output "vpc_id" {
  description = "ID of the VPC."
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = module.network.private_subnet_ids
}

output "parameter_path" {
  description = "SSM path where the network publishes its IDs."
  value       = module.network.parameter_path
}
