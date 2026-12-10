terraform {
  backend "s3" {
    key = "ch16/network-hub/terraform.tfstate"
  }
}
