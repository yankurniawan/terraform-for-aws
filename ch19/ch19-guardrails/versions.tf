terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source = "hashicorp/aws"
      # Telemetry rules need 6.69 or later.
      version = "~> 6.69"
    }
  }
}
