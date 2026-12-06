module "network" {
  source = "../../../modules/network"

  name           = "tfaws-prod"
  cidr_block     = "10.120.0.0/16"
  az_count       = 3
  parameter_path = "/tfaws/prod/network"
}
