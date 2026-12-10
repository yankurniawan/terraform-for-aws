provider "aws" {
  region = var.region

  assume_role {
    role_arn     = "arn:aws:iam::${var.account_id}:role/${var.deploy_role_name}"
    session_name = "terraform-network-hub"
  }

  allowed_account_ids = [var.account_id]

  default_tags {
    tags = {
      Project     = "terraform-for-aws"
      Chapter     = "16"
      Environment = "shared"
      ManagedBy   = "terraform"
    }
  }
}
