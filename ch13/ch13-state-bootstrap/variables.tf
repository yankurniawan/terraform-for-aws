variable "region" {
  description = "AWS region for the state bucket."
  type        = string
  default     = "ap-southeast-2"
}

variable "name" {
  description = "Prefix for the state bucket name."
  type        = string
  default     = "tfaws"
}
