terraform {
  backend "s3" {
    key = "ch15/stage/app/terraform.tfstate"
  }
}
