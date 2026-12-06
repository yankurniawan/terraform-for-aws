terraform {
  backend "s3" {
    # bucket, region, use_lockfile and encrypt come from backend.hcl.
    key = "ch14/site/terraform.tfstate"
  }
}
