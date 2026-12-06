variable "region" {
  description = "AWS region for the provider. IAM itself is global."
  type        = string
  default     = "ap-southeast-2"
}

variable "role_name" {
  description = "Name of the deploy role."
  type        = string
  default     = "terraform-deploy"
}

variable "trusted_principal_arns" {
  description = <<-EOT
    IAM roles allowed to assume the deploy role, such as a CI role in a
    shared-services account, or your own Identity Center role.
  EOT
  type        = list(string)

  validation {
    condition     = length(var.trusted_principal_arns) > 0
    error_message = "Trust at least one principal."
  }
}

variable "organization_id" {
  description = "Only principals in this organisation may assume the role."
  type        = string
  default     = null
}
