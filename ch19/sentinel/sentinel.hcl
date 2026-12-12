# A Sentinel policy set for HCP Terraform or Terraform Enterprise.
policy "rds-encrypted" {
  source            = "./rds-encrypted.sentinel"
  enforcement_level = "hard-mandatory"
}
