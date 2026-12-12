variable "account_id" {
  description = "AWS account for this environment, or null for any."
  type        = string
  default     = null
}

variable "protect" {
  description = "Deletion protection. Set false only to tear down."
  type        = bool
  default     = false
}
