terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source = "hashicorp/aws"
      # 6.29 added key_schema for DynamoDB global secondary indexes.
      version = "~> 6.29"
    }
  }
}
