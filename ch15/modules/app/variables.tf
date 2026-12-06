variable "environment" {
  description = "Environment name, such as dev. Also finds the network's parameters."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.environment))
    error_message = "environment must be lowercase letters, digits and hyphens."
  }
}

variable "log_level" {
  description = "Log level the application reads at startup."
  type        = string
  default     = "info"

  validation {
    condition     = contains(["debug", "info", "warn", "error"], var.log_level)
    error_message = "log_level must be debug, info, warn or error."
  }
}
