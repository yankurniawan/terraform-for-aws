terraform {
  # The bucket and region come from tf-init.sh, as in Chapter 15.
  backend "s3" {
    key = "ch22/stage/network/terraform.tfstate"
  }
}
