variable "region" {
  description = "AWS region."
  type        = string
  default     = "ap-southeast-2"
}

variable "replica_region" {
  description = "Region for the S3 replica bucket."
  type        = string
  default     = "ap-southeast-1"
}

variable "name" {
  description = "Prefix for resource names."
  type        = string
  default     = "tfaws"
}

variable "vpc_name" {
  description = "Name tag of the VPC created in Chapter 5."
  type        = string
  default     = "tfaws-dev"
}

variable "protect" {
  description = "Turn on deletion protection for the data stores."
  type        = bool
  default     = true
}

variable "orders_engine_version" {
  description = "Aurora PostgreSQL version for the orders database."
  type        = string
  default     = "18.4"
}

variable "orders_instance_count" {
  description = "Number of Aurora instances. Use 2 or more for high availability."
  type        = number
  default     = 1
}
