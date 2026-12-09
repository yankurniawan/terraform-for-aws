terraform {
  backend "s3" {
    key = "ch15/stage/network/terraform.tfstate"
  }
}
