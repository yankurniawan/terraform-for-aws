module "network" {
  source         = "../../../modules/network-lookup"
  parameter_path = "/shop/prod/network"
}

module "data" {
  source = "../../../modules/data"

  name                  = "shop-prod"
  database_subnet_ids   = module.network.database_subnet_ids
  security_group_id     = module.network.security_group_ids.data
  orders_capacity       = { min = 0.5, max = 8 }
  orders_instance_count = 2
  cache_max_storage_gb  = 5
  protect               = var.protect
  parameter_path        = "/shop/prod/data"
}
