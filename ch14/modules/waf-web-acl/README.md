# waf-web-acl

A WAF web ACL with a per-IP rate limit and a list of AWS managed rule
groups. Set `count_only = true` while you find out what the rules would
block, then switch it off.

```hcl
module "waf" {
  source = "../modules/waf-web-acl"

  name       = "my-site"
  scope      = "CLOUDFRONT"
  count_only = true
}
```
