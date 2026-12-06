variable "region" {
  description = "AWS region for the website bucket."
  type        = string
  default     = "ap-southeast-2"
}

variable "name" {
  description = "Prefix for resource names."
  type        = string
  default     = "tfaws"
}

variable "zone_name" {
  description = <<-EOT
    An existing public Route 53 hosted zone, such as example.com. Leave null
    to serve the site on its CloudFront address.
  EOT
  type        = string
  default     = null
}

variable "site_subdomain" {
  description = "Subdomain for the website, or \"\" for the zone apex."
  type        = string
  default     = "www"
}

variable "rate_limit" {
  description = "Requests allowed from one IP address in five minutes."
  type        = number
  default     = 1000
}
