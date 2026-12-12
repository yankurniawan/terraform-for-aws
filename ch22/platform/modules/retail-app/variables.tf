variable "name" {
  description = "Prefix for resource names, such as shop-dev."
  type        = string
}

variable "retail_version" {
  description = "Tag of the Retail Store images, for all five services."
  type        = string
  default     = "1.6.3"
}

variable "network" {
  description = "What the network stack published, from network-lookup."
  type = object({
    vpc_id             = string
    public_subnet_ids  = list(string)
    private_subnet_ids = list(string)
    security_group_ids = map(string)
  })
}

variable "data" {
  description = "What the data stack published, from data-lookup."
  type = object({
    orders = object({
      endpoint   = string
      port       = number
      database   = string
      secret_arn = string
    })
    carts = object({
      table_name = string
      table_arn  = string
    })
    checkout = object({
      endpoint = string
      port     = number
    })
  })
}

variable "certificate_arn" {
  description = "ACM certificate for HTTPS, or null to serve HTTP only."
  type        = string
  default     = null
}

variable "scaling" {
  description = "Minimum and maximum tasks for each service."
  type = object({
    min = number
    max = number
  })
  default = {
    min = 1
    max = 2
  }
}

variable "spot" {
  description = "Run services on Fargate Spot."
  type        = bool
  default     = false
}

variable "log_retention_days" {
  description = "Days to keep service logs."
  type        = number
  default     = 14
}

variable "protect" {
  description = "Turn on deletion protection for the load balancer."
  type        = bool
  default     = true
}
