terraform {
  # Cross-variable validation needs Terraform 1.9.
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source = "hashicorp/aws"
      # Regional NAT gateways need 6.24.
      version = ">= 6.24"
    }
  }
}
