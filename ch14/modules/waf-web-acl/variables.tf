variable "name" {
  description = "Name of the web ACL."
  type        = string
}

variable "scope" {
  description = "CLOUDFRONT for distributions, REGIONAL for ALBs and APIs."
  type        = string
  default     = "CLOUDFRONT"

  validation {
    condition     = contains(["CLOUDFRONT", "REGIONAL"], var.scope)
    error_message = "scope must be CLOUDFRONT or REGIONAL."
  }
}

variable "rate_limit" {
  description = "Requests allowed from one IP address in five minutes."
  type        = number
  default     = 1000

  validation {
    condition     = var.rate_limit >= 10
    error_message = "rate_limit must be at least 10."
  }
}

variable "managed_rule_groups" {
  description = "AWS managed rule groups, in the order they are evaluated."
  type        = list(string)
  default = [
    "AWSManagedRulesAmazonIpReputationList",
    "AWSManagedRulesCommonRuleSet",
    "AWSManagedRulesKnownBadInputsRuleSet",
  ]
}

variable "count_only" {
  description = "Count matching requests instead of blocking them."
  type        = bool
  default     = false
}
