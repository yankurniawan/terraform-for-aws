variable "region" {
  description = "AWS region."
  type        = string
  default     = "ap-southeast-2"
}

variable "name" {
  description = "Prefix for resource names."
  type        = string
  default     = "tfaws"
}

variable "key_admin_arns" {
  description = <<-EOT
    IAM roles that administer the KMS key. Empty means the role
    that runs Terraform.
  EOT
  type        = list(string)
  default     = []
}

variable "signing_key_version" {
  description = "Increase by one to generate and store a new signing key."
  type        = number
  default     = 1
}

variable "recovery_window_in_days" {
  description = <<-EOT
    Days a deleted secret can be restored. 0 deletes it at once,
    which is only sensible in a sandbox.
  EOT
  type        = number
  default     = 7
}
