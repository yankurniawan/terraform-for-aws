variable "region" {
  description = "AWS region for the provider. Organizations itself is global."
  type        = string
  default     = "ap-southeast-2"
}

variable "allowed_regions" {
  description = "Regions that workload accounts may use."
  type        = list(string)
  default     = ["ap-southeast-2", "us-east-1"]
}

variable "deploy_role_name" {
  description = "Name of the role Terraform uses in every account."
  type        = string
  default     = "terraform-deploy"
}

variable "admin_role_name" {
  description = "Role administrators use to create and change the deploy role."
  type        = string
  default     = "OrganizationAccountAccessRole"
}

variable "log_bucket_prefix" {
  description = "Prefix of the log archive buckets the Security OU protects."
  type        = string
  default     = "tfaws-org-trail"
}

variable "accounts" {
  description = <<-EOT
    Member accounts to create, keyed by account name. Each needs a unique
    email address and the key of an OU in local.ous.
  EOT
  type = map(object({
    email = string
    ou    = string
  }))
  default = {}
}
