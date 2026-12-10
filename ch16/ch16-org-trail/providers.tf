# The trail, in the management account, with your own credentials, like
# the organization configuration.
provider "aws" {
  region              = var.region
  allowed_account_ids = [var.management_account_id]

  default_tags {
    tags = local.tags
  }
}

# The bucket, in the log archive account.
provider "aws" {
  alias  = "log_archive"
  region = var.region

  assume_role {
    role_arn = join("", [
      "arn:aws:iam::${var.log_archive_account_id}:role/",
      var.log_archive_role_name,
    ])
    session_name = "terraform-org-trail"
  }

  allowed_account_ids = [var.log_archive_account_id]

  default_tags {
    tags = local.tags
  }
}

locals {
  tags = {
    Project     = "terraform-for-aws"
    Chapter     = "16"
    Environment = "shared"
    ManagedBy   = "terraform"
  }
}
