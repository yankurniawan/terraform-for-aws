data "aws_availability_zones" "available" {
  #checkov:skip=CKV_AWS_394:Accepted: an impaired AZ could shift the list
  state = "available"

  filter {
    name   = "zone-type"
    values = ["availability-zone"]
  }

  # Fail early, with a clear message, if the region is too small.
  lifecycle {
    postcondition {
      condition     = length(self.names) >= var.az_count
      error_message = "This region has fewer than ${var.az_count} AZs."
    }
  }
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, var.az_count)
}

resource "aws_vpc" "this" {
  #checkov:skip=CKV2_AWS_11:Flow logs are enabled centrally
  cidr_block           = var.cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = var.name
  }

  # VPC endpoints and EKS depend on DNS. Promise callers it stays on.
  lifecycle {
    postcondition {
      condition     = self.enable_dns_support && self.enable_dns_hostnames
      error_message = "DNS support and DNS hostnames must both be enabled."
    }
  }
}

# Every VPC has a default security group. With no rules, it allows nothing,
# so nobody can use it by accident.
resource "aws_default_security_group" "this" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${var.name}-default-unused"
  }
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = var.name
  }
}

# Public /24s at the start of the range; private /20s after them.
resource "aws_subnet" "public" {
  count = var.az_count

  vpc_id            = aws_vpc.this.id
  availability_zone = local.azs[count.index]
  cidr_block        = cidrsubnet(var.cidr_block, 8, count.index)

  tags = {
    Name = "${var.name}-public-${local.azs[count.index]}"
    Tier = "public"
  }
}

resource "aws_subnet" "private" {
  count = var.az_count

  vpc_id            = aws_vpc.this.id
  availability_zone = local.azs[count.index]
  cidr_block        = cidrsubnet(var.cidr_block, 4, count.index + 1)

  tags = {
    Name = "${var.name}-private-${local.azs[count.index]}"
    Tier = "private"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${var.name}-public"
  }
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "public" {
  count = var.az_count

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# No NAT gateway, to keep this example free. Chapter 5 shows how to add one.
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${var.name}-private"
  }
}

resource "aws_route_table_association" "private" {
  count = var.az_count

  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

# Publish the IDs other stacks need, at well-known names.
resource "aws_ssm_parameter" "vpc_id" {
  #checkov:skip=CKV2_AWS_34:Resource IDs, not secrets
  name  = "${var.parameter_path}/vpc_id"
  type  = "String"
  value = aws_vpc.this.id
}

resource "aws_ssm_parameter" "public_subnet_ids" {
  #checkov:skip=CKV2_AWS_34:Resource IDs, not secrets
  name  = "${var.parameter_path}/public_subnet_ids"
  type  = "StringList"
  value = join(",", aws_subnet.public[*].id)
}

resource "aws_ssm_parameter" "private_subnet_ids" {
  #checkov:skip=CKV2_AWS_34:Resource IDs, not secrets
  name  = "${var.parameter_path}/private_subnet_ids"
  type  = "StringList"
  value = join(",", aws_subnet.private[*].id)
}

# Warn, without failing, if what is published no longer matches the VPC.
check "published_vpc_id" {
  data "aws_ssm_parameter" "vpc_id" {
    name = aws_ssm_parameter.vpc_id.name
  }

  assert {
    condition = (
      data.aws_ssm_parameter.vpc_id.insecure_value == aws_vpc.this.id
    )
    error_message = "${aws_ssm_parameter.vpc_id.name} doesn't match the VPC ID."
  }
}
