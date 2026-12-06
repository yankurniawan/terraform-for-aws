variable "region" {
  description = "AWS region."
  type        = string
  default     = "ap-southeast-2"
}

variable "account_id" {
  description = "ID of the account to deploy into."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must be a 12-digit AWS account ID."
  }
}

variable "environment" {
  description = "Name of the environment this account holds, such as dev."
  type        = string
}

variable "deploy_role_name" {
  description = "Name of the deploy role in the target account."
  type        = string
  default     = "terraform-deploy"
}
