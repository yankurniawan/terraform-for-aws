# The hosted zone exists only when you have a domain.
data "aws_route53_zone" "main" {
  count = local.custom_domain ? 1 : 0

  name         = var.zone_name
  private_zone = false
}

locals {
  custom_domain = var.zone_name != null
  site_domain = (
    local.custom_domain ? "${var.site_subdomain}.${var.zone_name}" : null
  )
}

# Point the website's name at CloudFront, for IPv4 and IPv6.
resource "aws_route53_record" "site" {
  for_each = local.custom_domain ? toset(["A", "AAAA"]) : toset([])

  zone_id = data.aws_route53_zone.main[0].zone_id
  name    = local.site_domain
  type    = each.value

  alias {
    name                   = aws_cloudfront_distribution.site.domain_name
    zone_id                = aws_cloudfront_distribution.site.hosted_zone_id
    evaluate_target_health = false
  }
}
