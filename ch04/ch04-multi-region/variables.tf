variable "account_id" {
  description = "The only AWS account this configuration may change."
  type        = string
}

variable "region" {
  description = "Default region."
  type        = string
  default     = "ap-southeast-2"
}

variable "bucket_regions" {
  description = "Regions that each get a bucket."
  type        = set(string)
  default     = ["ap-southeast-2", "us-west-2"]
}
