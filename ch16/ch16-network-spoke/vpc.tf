data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 2)
}

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "tfaws-${var.environment}"
  }
}

# Small subnets that hold only the attachment's network interfaces, one /28
# per AZ, so the Transit Gateway never uses addresses your workloads need.
resource "aws_subnet" "attachment" {
  for_each = toset(local.azs)

  vpc_id            = aws_vpc.this.id
  availability_zone = each.value
  cidr_block = cidrsubnet(
    var.vpc_cidr, 12, index(local.azs, each.value)
  )

  tags = {
    Name = "tfaws-${var.environment}-tgw-${each.value}"
  }
}

# Stands in for the private route tables of a real VPC: every subnet that
# needs other VPCs gets the same route.
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "tfaws-${var.environment}-private"
  }
}

resource "aws_route_table_association" "attachment" {
  for_each = aws_subnet.attachment

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route" "to_hub" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = var.network_cidr
  transit_gateway_id     = data.aws_ec2_transit_gateway.hub.id

  # A route to a Transit Gateway needs an attachment that is available.
  depends_on = [aws_ec2_transit_gateway_route_table_association.this]
}
