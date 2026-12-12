terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source = "hashicorp/aws"
      # key_schema in a global secondary index needs 6.29.
      version = ">= 6.29"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.0"
    }
  }
}
