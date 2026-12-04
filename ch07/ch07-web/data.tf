# The VPC and subnets from Chapter 5, found by their tags.
data "aws_vpc" "main" {
  tags = {
    Name = var.vpc_name
  }
}

data "aws_subnets" "public" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.main.id]
  }

  tags = {
    Tier = "public"
  }
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.main.id]
  }

  tags = {
    Tier = "private"
  }
}

# The latest Amazon Linux 2023 AMI, published by AWS.
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# Our own AMI, built by Packer (only looked up when requested).
data "aws_ami" "web" {
  count = var.use_packer_ami ? 1 : 0

  owners      = ["self"]
  most_recent = true

  filter {
    name   = "name"
    values = ["tfaws-web-*"]
  }
}

data "aws_default_tags" "current" {}

# A pinned AMI wins, then a Packer AMI, then the latest Amazon Linux.
locals {
  ami_id = coalesce(
    var.ami_id,
    var.use_packer_ami ? data.aws_ami.web[0].id : null,
    data.aws_ssm_parameter.al2023.insecure_value,
  )
}
