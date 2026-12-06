output "url" {
  description = "HTTPS address of the site."
  value = "https://${coalesce(
    var.domain_name,
    aws_cloudfront_distribution.this.domain_name,
  )}"
}

output "bucket" {
  description = "Name of the bucket holding the site's files."
  value       = aws_s3_bucket.this.bucket
}

output "distribution_id" {
  description = "ID of the CloudFront distribution, for invalidations."
  value       = aws_cloudfront_distribution.this.id
}

output "distribution_arn" {
  description = "ARN of the CloudFront distribution."
  value       = aws_cloudfront_distribution.this.arn
}
