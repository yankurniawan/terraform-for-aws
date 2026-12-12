provider "aws" {
  region = "ap-southeast-2"

  # Refuse to run against the wrong account, if one is set.
  allowed_account_ids = var.account_id == null ? null : [var.account_id]

  default_tags {
    tags = {
      Project     = "shop"
      Environment = "stage"
      Owner       = "platform"
      Stack       = "network"
      ManagedBy   = "terraform"
    }
  }
}
