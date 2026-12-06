provider "aws" {
  region = var.region

  # Credentials for the target account come from assuming its deploy role.
  assume_role {
    role_arn     = "arn:aws:iam::${var.account_id}:role/${var.deploy_role_name}"
    session_name = "terraform-${var.environment}"
  }

  # Refuse to run against any other account, whatever the credentials say.
  allowed_account_ids = [var.account_id]

  default_tags {
    tags = {
      Project     = "terraform-for-aws"
      Chapter     = "16"
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}
