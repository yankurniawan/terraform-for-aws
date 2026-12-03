variable "name" {
  description = "Name prefix for all network resources."
  type        = string
  default     = "tfaws-dev"
}

variable "region" {
  description = "AWS region for the VPC."
  type        = string
  default     = "ap-southeast-2"
}

variable "cidr_block" {
  description = "IPv4 range for the VPC. Must be a /16."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition = (
      can(regex("^[0-9.]+/16$", var.cidr_block)) &&
      try(cidrhost(var.cidr_block, 0) == split("/", var.cidr_block)[0], false)
    )
    error_message = "cidr_block must be an IPv4 /16 network, such as 10.40.0.0/16."
  }
}

variable "az_count" {
  description = "Number of availability zones to use."
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 3
    error_message = "az_count must be 2 or 3."
  }
}

variable "enable_nat_gateway" {
  description = "Give private subnets outbound internet access through NAT gateways."
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "One shared NAT gateway, not one per AZ (cheaper, less resilient)."
  type        = bool
  default     = true
}
