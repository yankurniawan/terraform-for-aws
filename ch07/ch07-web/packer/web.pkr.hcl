packer {
  required_plugins {
    amazon = {
      source  = "github.com/hashicorp/amazon"
      version = "~> 1"
    }
  }
}

variable "region" {
  type    = string
  default = "ap-southeast-2"
}

# The latest Amazon Linux 2023 AMI, from the same SSM parameter as Terraform.
data "amazon-parameterstore" "al2023" {
  name   = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
  region = var.region
}

locals {
  timestamp = formatdate("YYYYMMDDhhmm", timestamp())
}

source "amazon-ebs" "web" {
  region        = var.region
  instance_type = "t3.micro"
  ssh_username  = "ec2-user"
  ami_name      = "tfaws-web-${local.timestamp}"

  # The same image the Terraform configuration falls back to.
  source_ami = data.amazon-parameterstore.al2023.value

  tags = {
    Name    = "tfaws-web-${local.timestamp}"
    Project = "terraform-for-aws"
    Role    = "web"
  }
}

build {
  sources = ["source.amazon-ebs.web"]

  provisioner "shell" {
    inline = [
      "sudo dnf update -y",
      "sudo dnf install -y nginx",
      "sudo systemctl enable nginx",
    ]
  }
}
