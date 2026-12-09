module "app" {
  source = "../../../modules/app"

  environment = "stage"
  log_level   = "info"
}
