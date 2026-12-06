# acm-certificate

Requests a public ACM certificate and validates it with DNS records in a
Route 53 hosted zone. The `arn` output is only known once the certificate
has been issued, so anything that uses it waits for validation.

```hcl
module "certificate" {
  source = "../modules/acm-certificate"

  domain_name = "www.example.com"
  zone_id     = data.aws_route53_zone.main.zone_id
  region      = "us-east-1" # for CloudFront
}
```
