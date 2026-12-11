provider "aws" {
  region = "ap-southeast-2"

  default_tags {
    tags = {
      Project     = "terraform-for-aws"
      Chapter     = "15"
      Environment = "stage"
      Owner       = "platform"
      Stack       = "network"
      ManagedBy   = "terraform"
    }
  }
}
