locals {
  # An empty subdomain serves the zone apex, such as example.com.
  site_domain = (
    var.zone_name == null ? null :
    var.site_subdomain == "" ? var.zone_name :
    "${var.site_subdomain}.${var.zone_name}"
  )
}

# The hosted zone and certificate exist only when you have a domain.
data "aws_route53_zone" "main" {
  count = var.zone_name == null ? 0 : 1

  name         = var.zone_name
  private_zone = false
}

module "certificate" {
  source = "../modules/acm-certificate"
  count  = var.zone_name == null ? 0 : 1

  domain_name = local.site_domain
  zone_id     = one(data.aws_route53_zone.main[*].zone_id)
  region      = "us-east-1"
}

module "waf" {
  source = "../modules/waf-web-acl"

  name  = "${var.name}-site"
  scope = "CLOUDFRONT"
}

module "site" {
  source = "../modules/static-site"

  name            = "${var.name}-site"
  domain_name     = local.site_domain
  zone_id         = one(data.aws_route53_zone.main[*].zone_id)
  certificate_arn = one(module.certificate[*].arn)
  web_acl_arn     = module.waf.arn
  source_dir      = "${path.module}/site"
}
