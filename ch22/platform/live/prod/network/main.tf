module "network" {
  source = "../../../modules/network"

  name           = "shop-prod"
  cidr_block     = "10.32.0.0/16"
  az_count       = 3
  nat_mode       = "regional"
  parameter_path = "/shop/prod/network"
}
