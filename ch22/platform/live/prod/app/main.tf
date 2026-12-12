module "network" {
  source         = "../../../modules/network-lookup"
  parameter_path = "/shop/prod/network"
}

module "data" {
  source         = "../../../modules/data-lookup"
  parameter_path = "/shop/prod/data"
}

module "app" {
  source = "../../../modules/retail-app"

  name = "shop-prod"

  network = {
    vpc_id             = module.network.vpc_id
    public_subnet_ids  = module.network.public_subnet_ids
    private_subnet_ids = module.network.private_subnet_ids
    security_group_ids = module.network.security_group_ids
  }

  data = {
    orders   = module.data.orders
    carts    = module.data.carts
    checkout = module.data.checkout
  }

  scaling            = { min = 2, max = 6 }
  spot               = false
  log_retention_days = 30
  protect            = var.protect
}
