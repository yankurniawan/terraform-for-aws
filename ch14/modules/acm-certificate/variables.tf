variable "domain_name" {
  description = "Main domain name on the certificate."
  type        = string
}

variable "subject_alternative_names" {
  description = "Other names the certificate should cover."
  type        = list(string)
  default     = []
}

variable "zone_id" {
  description = "Route 53 hosted zone where validation records are created."
  type        = string
}

variable "region" {
  description = <<-EOT
    Region for the certificate. Use "us-east-1" for CloudFront. Leave null
    to use the provider's region, for load balancers and API Gateway.
  EOT
  type        = string
  default     = null
}
