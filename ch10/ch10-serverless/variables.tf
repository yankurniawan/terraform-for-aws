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

variable "log_retention_days" {
  description = "How long to keep Lambda and API Gateway logs."
  type        = number
  default     = 14
}

variable "notify_email" {
  description = "Email address to notify about new orders (optional)."
  type        = string
  default     = null
}
