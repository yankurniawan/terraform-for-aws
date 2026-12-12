variable "name" {
  description = "Prefix for resource names, such as shop-dev."
  type        = string
}

variable "database_subnet_ids" {
  description = "Subnets for the database and the cache."
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group for the data tier."
  type        = string
}

variable "orders_engine_version" {
  description = "Aurora PostgreSQL version."
  type        = string
  default     = "18.4"
}

variable "orders_capacity" {
  description = <<-EOT
    Aurora Serverless v2 capacity range, in ACUs. A minimum of 0 lets
    the database pause when idle.
  EOT
  type = object({
    min = number
    max = number
  })
  default = {
    min = 0
    max = 2
  }

  validation {
    condition     = var.orders_capacity.min <= var.orders_capacity.max
    error_message = "orders_capacity.min can't be more than max."
  }
}

variable "orders_instance_count" {
  description = "Aurora instances. Two or more puts a reader in another AZ."
  type        = number
  default     = 1
}

variable "cache_max_storage_gb" {
  description = "Upper limit on cache storage, in GB."
  type        = number
  default     = 1
}

variable "protect" {
  description = <<-EOT
    Turn on deletion protection and longer backups. Set false only to
    tear down.
  EOT
  type        = bool
  default     = true
}

variable "final_snapshot" {
  description = <<-EOT
    Snapshot the orders database when it's deleted. Set false only where
    the data doesn't matter, such as dev.
  EOT
  type        = bool
  default     = true
}

variable "parameter_path" {
  description = "SSM path where the data tier's endpoints are published."
  type        = string
}
