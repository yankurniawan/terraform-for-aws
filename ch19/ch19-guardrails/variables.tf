variable "region" {
  description = "Default AWS region for the provider."
  type        = string
  default     = "ap-southeast-2"
}

variable "regions" {
  description = <<-EOT
    Regions to apply the regional settings in. The defaults are the
    regions Chapter 16's SCP allows.
  EOT
  type        = set(string)
  default     = ["ap-southeast-2", "us-east-1"]
}

variable "name" {
  description = "Prefix for resource names."
  type        = string
  default     = "tfaws"
}

variable "flow_log_retention_days" {
  description = "Days CloudWatch Logs keeps VPC flow logs."
  type        = number
  default     = 30
}
