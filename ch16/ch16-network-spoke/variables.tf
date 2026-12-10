variable "region" {
  description = "AWS region. Must match the Transit Gateway's region."
  type        = string
  default     = "ap-southeast-2"
}

variable "account_id" {
  description = "ID of the account the VPC goes in."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must be a 12-digit AWS account ID."
  }
}

variable "network_account_id" {
  description = "ID of the account that owns the Transit Gateway."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.network_account_id))
    error_message = "network_account_id must be a 12-digit AWS account ID."
  }
}

variable "deploy_role_name" {
  description = "Name of the deploy role in both accounts."
  type        = string
  default     = "terraform-deploy"
}

variable "environment" {
  description = "Name of the environment this VPC belongs to, such as dev."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC. Must not overlap any other VPC."
  type        = string
}

variable "hub_name" {
  description = "Name of the Transit Gateway, as set in ch16-network-hub."
  type        = string
  default     = "tfaws-hub"
}

variable "route_table" {
  description = "Transit Gateway route table to associate the VPC with."
  type        = string
}

variable "propagate_to" {
  description = "Transit Gateway route tables that learn this VPC's CIDR."
  type        = set(string)
}

variable "network_cidr" {
  description = "Range the VPC sends to the Transit Gateway."
  type        = string
  default     = "10.0.0.0/8"
}
