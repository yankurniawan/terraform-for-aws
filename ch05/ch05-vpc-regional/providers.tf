provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = "terraform-for-aws"
      Chapter   = "05"
      ManagedBy = "terraform"
    }
  }

  # Chapter 9 tags the subnets for EKS load balancers. Leave those tags alone.
  ignore_tags {
    key_prefixes = ["kubernetes.io/"]
  }
}
