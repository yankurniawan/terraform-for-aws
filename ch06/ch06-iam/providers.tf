provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = "terraform-for-aws"
      Chapter   = "06"
      ManagedBy = "terraform"
    }
  }
}
