variable "project" {
  description = "Short project name, used in resource names."
  type        = string
  default     = "tfaws"
}

variable "environment" {
  description = "Deployment environment."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "buckets" {
  description = "Buckets to create, keyed by purpose."
  type = map(object({
    versioning      = optional(bool, false)
    expiration_days = optional(number)
    noncurrent_days = optional(number, 30)
  }))

  validation {
    condition = alltrue([
      for k in keys(var.buckets) : can(regex("^[a-z0-9-]+$", k))
    ])
    error_message = "Bucket keys must be lowercase letters, digits and hyphens."
  }
}
