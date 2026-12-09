variable "region" {
  description = "AWS region for the provider. IAM itself is global."
  type        = string
  default     = "ap-southeast-2"
}

variable "github_org" {
  description = "GitHub organisation or user that owns the repository."
  type        = string
}

variable "github_repo" {
  description = "Name of the repository whose workflows may use the roles."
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

variable "environments" {
  description = <<-EOT
    One entry per GitHub environment: the branch that deploys to it,
    and the state key prefix of its stacks.
  EOT
  type = map(object({
    branch       = string
    state_prefix = string
  }))
  default = {
    dev = {
      branch       = "dev"
      state_prefix = "ch15/dev/"
    }
    stage = {
      branch       = "stage"
      state_prefix = "ch15/stage/"
    }
    production = {
      branch       = "main"
      state_prefix = "ch15/prod/"
    }
  }

  validation {
    condition     = !contains(keys(var.environments), "plan")
    error_message = "The name plan is taken by the plan role."
  }
}

variable "state_bucket" {
  description = "Name of the state bucket from Chapter 13."
  type        = string
}

variable "oidc_provider_arn" {
  description = <<-EOT
    ARN of an existing GitHub OIDC provider in this account, such as the one
    from Chapter 6. Null to create one.
  EOT
  type        = string
  default     = null
}
