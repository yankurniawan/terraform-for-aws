terraform {
  backend "s3" {
    key = "ch15/dev/network/terraform.tfstate"
  }
}
