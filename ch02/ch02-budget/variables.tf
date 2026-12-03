variable "alert_email" {
  description = "Email address that receives budget alerts."
  type        = string
}

variable "monthly_limit_usd" {
  description = "Monthly spending limit in US dollars."
  type        = number
  default     = 10
}
