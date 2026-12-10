# The VPC and its attachment, in the workload account.
provider "aws" {
  region = var.region

  assume_role {
    role_arn     = "arn:aws:iam::${var.account_id}:role/${var.deploy_role_name}"
    session_name = "terraform-${var.environment}"
  }

  allowed_account_ids = [var.account_id]

  default_tags {
    tags = local.tags
  }
}

# Acceptance and routing, in the account that owns the Transit Gateway.
provider "aws" {
  alias  = "network"
  region = var.region

  assume_role {
    role_arn = join("", [
      "arn:aws:iam::${var.network_account_id}:role/",
      var.deploy_role_name,
    ])
    session_name = "terraform-${var.environment}-attach"
  }

  allowed_account_ids = [var.network_account_id]

  default_tags {
    tags = local.tags
  }
}

locals {
  tags = {
    Project     = "terraform-for-aws"
    Chapter     = "16"
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}
