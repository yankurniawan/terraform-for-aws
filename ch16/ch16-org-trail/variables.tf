variable "region" {
  description = "Home region of the trail and its bucket."
  type        = string
  default     = "ap-southeast-2"
}

variable "management_account_id" {
  description = "ID of the management account, where the trail lives."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.management_account_id))
    error_message = "management_account_id must be a 12-digit account ID."
  }
}

variable "log_archive_account_id" {
  description = "ID of the log archive account, where the bucket lives."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.log_archive_account_id))
    error_message = "log_archive_account_id must be a 12-digit account ID."
  }
}

variable "log_archive_role_name" {
  description = <<-EOT
    Role to assume in the log archive account. The deploy role creates the
    bucket; only the administrator role may delete it.
  EOT
  type        = string
  default     = "terraform-deploy"
}

variable "trail_name" {
  description = "Name of the organization trail."
  type        = string
  default     = "tfaws-org"
}

variable "bucket_prefix" {
  description = "Start of the bucket name. Must match the protect-logs SCP."
  type        = string
  default     = "tfaws-org-trail"
}

variable "retention_days" {
  description = "Days to keep log files before they expire."
  type        = number
  default     = 365
}

variable "force_destroy" {
  description = "Let destroy delete a bucket that still holds logs."
  type        = bool
  default     = false
}
