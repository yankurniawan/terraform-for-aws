variable "region" {
  description = "AWS region for the provider. IAM itself is global."
  type        = string
  default     = "ap-southeast-2"
}

variable "github_org" {
  description = "GitHub organisation or user that owns the repository."
  type        = string
}

variable "github_repo" {
  description = "Name of the repository whose workflows may use the role."
  type        = string
}

variable "github_owner_id" {
  description = "Numeric ID of the GitHub user or organisation."
  type        = number
}

variable "github_repo_id" {
  description = "Numeric ID of the GitHub repository."
  type        = number
}

variable "oidc_provider_arn" {
  description = <<-EOT
    ARN of an existing GitHub OIDC provider in this account. Null to
    create one.
  EOT
  type        = string
  default     = null
}
