variable "region" {
  description = "AWS region."
  type        = string
  default     = "ap-southeast-2"
}

variable "name" {
  description = "Name of the EKS cluster."
  type        = string
  default     = "tfaws"
}

variable "vpc_name" {
  description = "Name tag of the VPC created in Chapter 5."
  type        = string
  default     = "tfaws-dev"
}

variable "kubernetes_version" {
  description = "Kubernetes minor version for the cluster."
  type        = string
  default     = "1.36"
}

variable "api_allowed_cidrs" {
  description = "IP ranges allowed to reach the public Kubernetes API endpoint."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "admin_role_arns" {
  description = "IAM roles to give cluster administrator access."
  type        = list(string)

  validation {
    condition = length(var.admin_role_arns) > 0 && alltrue([
      for arn in var.admin_role_arns : startswith(arn, "arn:aws:iam::")
    ])
    error_message = "List one or more role ARNs (arn:aws:iam::...) for kubectl."
  }
}
