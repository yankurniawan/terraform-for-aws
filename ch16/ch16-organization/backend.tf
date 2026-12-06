terraform {
  backend "s3" {
    key = "ch16/organization/terraform.tfstate"
  }
}
