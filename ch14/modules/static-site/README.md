# static-site

A static website in a private S3 bucket, served by CloudFront with HTTPS
and security headers. Without a custom domain, the site is served on its
CloudFront address. With one, pass `domain_name`, `zone_id` and an issued
`certificate_arn`, and the module also creates Route 53 alias records. The
certificate and the WAF web ACL are created outside the module.

## Inputs

| Name | Description | Default |
|---|---|---|
| `name` | Name for the bucket prefix and other resources | required |
| `domain_name` | Custom domain; null for the CloudFront address | `null` |
| `zone_id` | Route 53 hosted zone; required with a domain | `null` |
| `certificate_arn` | ACM certificate in us-east-1; required with a domain | `null` |
| `web_acl_arn` | WAF web ACL with CLOUDFRONT scope | `null` |
| `source_dir` | Files to upload; null to manage content elsewhere | `null` |
| `cache` | `max_age` and `error_max_age`, in seconds | `300` and `60` |
| `price_class` | CloudFront price class | `PriceClass_All` |

## Outputs

| Name | Description |
|---|---|
| `url` | HTTPS address of the site |
| `bucket` | Bucket holding the site's files |
| `distribution_id` | Distribution ID, for invalidations |
| `distribution_arn` | Distribution ARN |

## Things to know

- `force_destroy` is on: destroying the site deletes the bucket's content.
  Keep the content in `source_dir`, or in a pipeline that can deploy it again.
- The origin access control is named after `name`, and those names must be
  unique in the account. Give every site its own `name`, even in different
  configurations.
