module "network" {
  source         = "../../../modules/network-lookup"
  parameter_path = "/shop/dev/network"
}

module "data" {
  source = "../../../modules/data"

  name                  = "shop-dev"
  database_subnet_ids   = module.network.database_subnet_ids
  security_group_id     = module.network.security_group_ids.data
  orders_capacity       = { min = 0, max = 2 }
  orders_instance_count = 1
  cache_max_storage_gb  = 1
  protect               = var.protect
  final_snapshot        = false # dev data is disposable
  parameter_path        = "/shop/dev/data"
}
