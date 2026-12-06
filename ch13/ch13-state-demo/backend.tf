terraform {
  backend "s3" {
    # bucket, region, use_lockfile and encrypt come from backend.hcl.
    key = "ch13/state-demo/terraform.tfstate"
  }
}
