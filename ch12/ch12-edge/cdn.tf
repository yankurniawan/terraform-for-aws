# Lets CloudFront sign its requests to the private bucket.
resource "aws_cloudfront_origin_access_control" "site" {
  name                              = "${var.name}-site"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# Policies that AWS manages and keeps up to date.
data "aws_cloudfront_cache_policy" "optimized" {
  name = "Managed-CachingOptimized"
}

data "aws_cloudfront_response_headers_policy" "security" {
  name = "Managed-SecurityHeadersPolicy"
}

locals {
  security_headers_policy_id = (
    data.aws_cloudfront_response_headers_policy.security.id
  )
}

resource "aws_cloudfront_distribution" "site" {
  comment             = "${var.name} website"
  enabled             = true
  is_ipv6_enabled     = true
  http_version        = "http2and3"
  price_class         = "PriceClass_All"
  default_root_object = "index.html"
  aliases             = local.custom_domain ? [local.site_domain] : []
  web_acl_id          = aws_wafv2_web_acl.site.arn

  origin {
    origin_id                = "site-bucket"
    domain_name              = aws_s3_bucket.site.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.site.id
  }

  default_cache_behavior {
    target_origin_id           = "site-bucket"
    viewer_protocol_policy     = "redirect-to-https"
    allowed_methods            = ["GET", "HEAD"]
    cached_methods             = ["GET", "HEAD"]
    compress                   = true
    cache_policy_id            = data.aws_cloudfront_cache_policy.optimized.id
    response_headers_policy_id = local.security_headers_policy_id
  }

  # Without s3:ListBucket, S3 answers 403 for missing files.
  custom_error_response {
    error_code            = 403
    response_code         = 404
    response_page_path    = "/error.html"
    error_caching_min_ttl = 60
  }

  viewer_certificate {
    cloudfront_default_certificate = !local.custom_domain
    acm_certificate_arn = one(
      aws_acm_certificate_validation.site[*].certificate_arn
    )
    ssl_support_method = local.custom_domain ? "sni-only" : null
    minimum_protocol_version = (
      local.custom_domain ? "TLSv1.2_2025" : "TLSv1"
    )
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }
}
