provider "aws" {
  region              = var.region
  allowed_account_ids = [var.account_id]

  default_tags {
    tags = {
      Project   = "terraform-for-aws"
      Chapter   = "04"
      ManagedBy = "terraform"
    }
  }
}
