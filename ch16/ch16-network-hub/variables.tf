variable "region" {
  description = "AWS region for the Transit Gateway."
  type        = string
  default     = "ap-southeast-2"
}

variable "account_id" {
  description = "ID of the account that owns the network hub."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must be a 12-digit AWS account ID."
  }
}

variable "deploy_role_name" {
  description = "Name of the deploy role in the network account."
  type        = string
  default     = "terraform-deploy"
}

variable "name" {
  description = "Name of the Transit Gateway, and prefix for its route tables."
  type        = string
  default     = "tfaws-hub"
}

variable "amazon_side_asn" {
  description = "Private ASN for the AWS side of the Transit Gateway."
  type        = number
  default     = 64512
}

variable "route_tables" {
  description = "One route table per group of VPCs that share reachability."
  type        = set(string)
  default     = ["prod", "nonprod", "shared"]
}

variable "share_with" {
  description = <<-EOT
    ARNs of the organisation or OUs to share the Transit Gateway with.
    Leave empty when every VPC is in the network account.
  EOT
  type        = list(string)
  default     = []
}
