module "network" {
  source = "../../../modules/network"

  name           = "tfaws-dev"
  cidr_block     = "10.110.0.0/16"
  az_count       = 2
  parameter_path = "/tfaws/dev/network"
}
