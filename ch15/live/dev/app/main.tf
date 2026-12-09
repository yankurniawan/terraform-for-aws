module "app" {
  source = "../../../modules/app"

  environment = "dev"
  log_level   = "debug"
}
