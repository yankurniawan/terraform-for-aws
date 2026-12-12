terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.24"
    }
  }

  # All three steps share one state file, so each step continues
  # from the last one.
  backend "local" {
    path = "../orders.tfstate"
  }
}

provider "aws" {
  region = "ap-southeast-2"

  default_tags {
    tags = {
      Project   = "terraform-for-aws"
      Chapter   = "20"
      ManagedBy = "terraform"
    }
  }
}
