variable "region" {
  description = "AWS region."
  type        = string
  default     = "ap-southeast-2"
}

variable "name" {
  description = "Prefix for parameter names."
  type        = string
  default     = "tfaws"
}

variable "api_key_version" {
  description = "Increase this number to generate and store a new API key."
  type        = number
  default     = 1
}
