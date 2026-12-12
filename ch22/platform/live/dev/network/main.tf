module "network" {
  source = "../../../modules/network"

  name           = "shop-dev"
  cidr_block     = "10.30.0.0/16"
  az_count       = 2
  nat_mode       = "single"
  parameter_path = "/shop/dev/network"
}
