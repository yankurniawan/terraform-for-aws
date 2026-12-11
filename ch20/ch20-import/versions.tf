terraform {
  # terraform query needs 1.14; import by identity needs 1.12.
  required_version = ">= 1.14"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.24"
    }
  }
}
