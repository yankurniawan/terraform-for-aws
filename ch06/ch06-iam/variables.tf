variable "region" {
  description = "AWS region."
  type        = string
  default     = "ap-southeast-2"
}

variable "github_org" {
  description = "GitHub user or organisation that owns the repository."
  type        = string
}

variable "github_repo" {
  description = "GitHub repository allowed to assume the plan role."
  type        = string
}

variable "github_owner_id" {
  description = "Numeric ID of the GitHub user or organisation."
  type        = number
}

variable "github_repo_id" {
  description = "Numeric ID of the GitHub repository."
  type        = number
}
