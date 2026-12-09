variable "name" {
  description = "Name used for the bucket prefix and other resources."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,30}[a-z0-9]$", var.name))
    error_message = <<-EOT
      name must be 3 to 32 lowercase letters, digits or hyphens,
      starting and ending with a letter or digit.
    EOT
  }
}

variable "domain_name" {
  description = <<-EOT
    Custom domain for the site, such as www.example.com. Null to serve the
    site on its CloudFront address only.
  EOT
  type        = string
  default     = null
}

variable "zone_id" {
  description = "Route 53 hosted zone for domain_name. Required with a domain."
  type        = string
  default     = null

  validation {
    condition     = (var.zone_id == null) == (var.domain_name == null)
    error_message = "Set zone_id when, and only when, domain_name is set."
  }
}

variable "certificate_arn" {
  description = "Issued ACM certificate in us-east-1. Required with a domain."
  type        = string
  default     = null

  validation {
    condition     = (var.certificate_arn == null) == (var.domain_name == null)
    error_message = "Set certificate_arn when, and only when, domain_name is set."
  }

  validation {
    condition = var.certificate_arn == null || can(
      regex("^arn:aws:acm:us-east-1:", var.certificate_arn)
    )
    error_message = "CloudFront needs a certificate in us-east-1."
  }
}

variable "web_acl_arn" {
  description = "ARN of a WAF web ACL with CLOUDFRONT scope. Null for none."
  type        = string
  default     = null
}

variable "source_dir" {
  description = "Directory of files to upload. Null to manage content elsewhere."
  type        = string
  default     = null
}

variable "cache" {
  description = "How long browsers and CloudFront keep files, in seconds."
  type = object({
    max_age       = optional(number, 300)
    error_max_age = optional(number, 60)
  })
  default  = {}
  nullable = false
}

variable "price_class" {
  description = "CloudFront price class."
  type        = string
  default     = "PriceClass_All"

  validation {
    condition = contains(
      ["PriceClass_All", "PriceClass_200", "PriceClass_100"],
      var.price_class,
    )
    error_message = "price_class must be a valid CloudFront price class."
  }
}
