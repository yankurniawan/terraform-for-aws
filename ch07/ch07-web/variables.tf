variable "region" {
  description = "AWS region."
  type        = string
  default     = "ap-southeast-2"
}

variable "name" {
  description = "Name prefix for the web tier."
  type        = string
  default     = "tfaws-web"
}

variable "vpc_name" {
  description = "Name tag of the VPC created in Chapter 5."
  type        = string
  default     = "tfaws-dev"
}

variable "instance_type" {
  description = "EC2 instance type for web servers."
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Minimum number of web servers."
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum number of web servers."
  type        = number
  default     = 4
}

variable "ami_id" {
  description = "AMI to pin. Leave null to use Packer or the latest image."
  type        = string
  default     = null
}

variable "use_packer_ami" {
  description = "Use the newest tfaws-web-* AMI built by Packer."
  type        = bool
  default     = false
}
