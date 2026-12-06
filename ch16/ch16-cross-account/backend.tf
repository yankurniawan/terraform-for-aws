terraform {
  backend "s3" {
    key = "ch16/cross-account/terraform.tfstate"
  }
}
