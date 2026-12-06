module "app" {
  source = "../../../modules/app"

  environment = "prod"
  log_level   = "warn"
}
