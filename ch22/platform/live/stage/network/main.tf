module "network" {
  source = "../../../modules/network"

  name           = "shop-stage"
  cidr_block     = "10.31.0.0/16"
  az_count       = 2
  nat_mode       = "single"
  parameter_path = "/shop/stage/network"
}
