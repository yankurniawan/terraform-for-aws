terraform {
  backend "s3" {
    key = "ch16/network-spoke/terraform.tfstate"
  }
}
