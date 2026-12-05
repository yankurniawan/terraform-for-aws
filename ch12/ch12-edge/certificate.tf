# CloudFront only uses certificates from us-east-1.
resource "aws_acm_certificate" "site" {
  count  = local.custom_domain ? 1 : 0
  region = "us-east-1"

  domain_name       = local.site_domain
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

# Publish the records ACM asks for, to prove we control the domain.
resource "aws_route53_record" "certificate_validation" {
  for_each = {
    for o in flatten(aws_acm_certificate.site[*].domain_validation_options) :
    o.domain_name => o
  }

  zone_id         = data.aws_route53_zone.main[0].zone_id
  name            = each.value.resource_record_name
  type            = each.value.resource_record_type
  records         = [each.value.resource_record_value]
  ttl             = 300
  allow_overwrite = true
}

# Wait until ACM has issued the certificate.
resource "aws_acm_certificate_validation" "site" {
  count  = local.custom_domain ? 1 : 0
  region = "us-east-1"

  certificate_arn = aws_acm_certificate.site[0].arn
  validation_record_fqdns = [
    for r in aws_route53_record.certificate_validation : r.fqdn
  ]
}
