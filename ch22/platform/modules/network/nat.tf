# ----- single: one zonal NAT gateway, in the first public subnet

resource "aws_eip" "nat" {
  count  = var.nat_mode == "single" ? 1 : 0
  domain = "vpc"

  tags = {
    Name = "${var.name}-nat"
  }
}

resource "aws_nat_gateway" "single" {
  count = var.nat_mode == "single" ? 1 : 0

  allocation_id = aws_eip.nat[0].id
  subnet_id     = aws_subnet.public[0].id

  tags = {
    Name = "${var.name}-nat"
  }

  depends_on = [aws_internet_gateway.this]
}

# ----- regional: AWS runs it in every AZ the private subnets use

resource "aws_nat_gateway" "regional" {
  count = var.nat_mode == "regional" ? 1 : 0

  vpc_id            = aws_vpc.this.id
  availability_mode = "regional"

  tags = {
    Name = "${var.name}-nat"
  }

  depends_on = [aws_internet_gateway.this]
}

locals {
  nat_gateway_id = one(concat(
    aws_nat_gateway.single[*].id,
    aws_nat_gateway.regional[*].id,
  ))
}

resource "aws_route" "private_internet" {
  count = var.nat_mode == "none" ? 0 : 1

  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = local.nat_gateway_id
}

# ----- Free gateway endpoints: S3 and DynamoDB traffic skips NAT

resource "aws_vpc_endpoint" "gateway" {
  for_each = toset(["s3", "dynamodb"])

  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${data.aws_region.current.region}.${each.key}"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]

  tags = {
    Name = "${var.name}-${each.key}"
  }
}

data "aws_region" "current" {}
