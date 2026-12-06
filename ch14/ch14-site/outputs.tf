output "site_url" {
  description = "Address of the website."
  value       = module.site.url
}

output "distribution_id" {
  description = "ID of the CloudFront distribution."
  value       = module.site.distribution_id
}
