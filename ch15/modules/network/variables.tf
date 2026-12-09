variable "name" {
  description = "Name for the VPC and its resources, such as tfaws-dev."
  type        = string
}

variable "cidr_block" {
  description = "IPv4 range for the VPC. Must be a /16."
  type        = string

  validation {
    condition = (
      can(regex("^[0-9.]+/16$", var.cidr_block)) &&
      try(cidrhost(var.cidr_block, 0) == split("/", var.cidr_block)[0], false)
    )
    error_message = "cidr_block must be an IPv4 /16 network, such as 10.110.0.0/16."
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

variable "parameter_path" {
  description = "SSM path where the network's IDs are published."
  type        = string

  validation {
    condition     = can(regex("^(/[a-z0-9_-]+)+$", var.parameter_path))
    error_message = <<-EOT
      parameter_path must start with /, not end with /, and use only
      lowercase letters, digits, _ and - between single slashes.
    EOT
  }
}
