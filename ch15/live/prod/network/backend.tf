terraform {
  backend "s3" {
    key = "ch15/prod/network/terraform.tfstate"
  }
}
