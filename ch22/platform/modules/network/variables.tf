variable "name" {
  description = "Name for the VPC and its resources, such as shop-dev."
  type        = string
}

variable "cidr_block" {
  description = "IPv4 range for the VPC. Must be a /16."
  type        = string

  validation {
    condition     = endswith(var.cidr_block, "/16")
    error_message = "cidr_block must be a /16, such as 10.30.0.0/16."
  }
}

variable "az_count" {
  description = "Number of Availability Zones to use."
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 3
    error_message = "az_count must be 2 or 3: Aurora needs two."
  }
}

variable "nat_mode" {
  description = <<-EOT
    Outbound internet access for private subnets: none, single (one
    zonal NAT gateway) or regional (one regional NAT gateway, in every
    AZ the subnets use).
  EOT
  type        = string
  default     = "single"

  validation {
    condition     = contains(["none", "single", "regional"], var.nat_mode)
    error_message = "nat_mode must be none, single or regional."
  }
}

variable "app_port" {
  description = "Port the application containers listen on."
  type        = number
  default     = 8080
}

variable "parameter_path" {
  description = "SSM path where the network's IDs are published."
  type        = string

  validation {
    condition     = can(regex("^/[a-z0-9/_-]+[^/]$", var.parameter_path))
    error_message = "parameter_path must start with / and not end with /."
  }
}
