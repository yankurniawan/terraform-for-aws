# The hub. Nothing joins it by default: every attachment must be accepted,
# and every route table association and propagation is explicit.
resource "aws_ec2_transit_gateway" "this" {
  description     = "Hub for every VPC in the organisation"
  amazon_side_asn = var.amazon_side_asn

  auto_accept_shared_attachments  = "disable"
  default_route_table_association = "disable"
  default_route_table_propagation = "disable"
  dns_support                     = "enable"

  tags = {
    Name = var.name
  }
}

# One route table per group. A VPC is associated with one table, which
# decides where it can send traffic; it propagates its CIDR into others,
# which decides who can reach it.
resource "aws_ec2_transit_gateway_route_table" "this" {
  for_each = var.route_tables

  transit_gateway_id = aws_ec2_transit_gateway.this.id

  tags = {
    Name = "${var.name}-${each.key}"
  }
}
