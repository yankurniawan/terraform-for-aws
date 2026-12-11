# Apply in the management account, or in your only account if you don't
# use AWS Organizations: cost allocation tags are managed by the payer.
provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = "terraform-for-aws"
      Chapter     = "21"
      Environment = "shared"
      Owner       = var.owner
      ManagedBy   = "terraform"
    }
  }
}
