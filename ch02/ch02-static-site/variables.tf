variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "ap-southeast-2"
}

variable "bucket_prefix" {
  description = "Prefix for the bucket name. The provider adds a unique suffix."
  type        = string
  default     = "tfaws-site-"
}
