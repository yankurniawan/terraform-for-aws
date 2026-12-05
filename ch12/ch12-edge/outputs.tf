output "site_url" {
  description = "Address of the website."
  value = (
    local.custom_domain
    ? "https://${local.site_domain}"
    : "https://${aws_cloudfront_distribution.site.domain_name}"
  )
}

output "distribution_id" {
  description = "ID of the CloudFront distribution."
  value       = aws_cloudfront_distribution.site.id
}

output "bucket" {
  description = "Name of the private website bucket."
  value       = aws_s3_bucket.site.bucket
}
