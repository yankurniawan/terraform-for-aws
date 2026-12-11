variable "region" {
  description = "AWS region for the provider. Cost resources are global."
  type        = string
  default     = "ap-southeast-2"
}

variable "name" {
  description = "Prefix for budget and monitor names."
  type        = string
  default     = "tfaws"
}

variable "owner" {
  description = "Team that owns these resources, for the Owner tag."
  type        = string
  default     = "platform"
}

variable "alert_email" {
  description = "Email address for budget and anomaly alerts."
  type        = string
}

variable "cost_allocation_tags" {
  description = "Tag keys to activate for cost allocation."
  type        = set(string)
  default     = ["Project", "Environment", "Owner"]
}

variable "total_budget" {
  description = "Monthly budget for the whole account, in USD."
  type        = number
  default     = 100
}

variable "environment_budgets" {
  description = "Monthly budget per Environment tag value, in USD."
  type        = map(number)
  default = {
    dev   = 20
    stage = 20
    prod  = 50
  }
}

variable "anomaly_threshold" {
  description = "Alert on anomalies with at least this impact, in USD."
  type        = number
  default     = 10
}
