module "network" {
  source = "../../../modules/network"

  name           = "tfaws-stage"
  cidr_block     = "10.115.0.0/16"
  az_count       = 2
  parameter_path = "/tfaws/stage/network"
}
