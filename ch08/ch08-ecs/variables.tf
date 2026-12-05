variable "region" {
  description = "AWS region."
  type        = string
  default     = "ap-southeast-2"
}

variable "name" {
  description = "Name of the ECS cluster and prefix for its resources."
  type        = string
  default     = "tfaws"
}

variable "vpc_name" {
  description = "Name tag of the VPC created in Chapter 5."
  type        = string
  default     = "tfaws-dev"
}

variable "podinfo_image" {
  description = "Container image for podinfo."
  type        = string
  default     = "ghcr.io/stefanprodan/podinfo:6.14.0"
}

variable "retail_version" {
  description = "Image tag for the Retail Store Sample App."
  type        = string
  default     = "1.6.3"
}
