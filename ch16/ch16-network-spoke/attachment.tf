locals {
  cross_account = var.account_id != var.network_account_id

  # The accepter's ID is the attachment's ID. Using it makes routing in the
  # network account wait until the attachment has been accepted.
  attachment_id = (
    local.cross_account
    ? aws_ec2_transit_gateway_vpc_attachment_accepter.this[0].id
    : aws_ec2_transit_gateway_vpc_attachment.this.id
  )
}

# Requested from the workload account.
resource "aws_ec2_transit_gateway_vpc_attachment" "this" {
  transit_gateway_id = data.aws_ec2_transit_gateway.hub.id
  vpc_id             = aws_vpc.this.id
  subnet_ids         = [for s in aws_subnet.attachment : s.id]
  dns_support        = "enable"

  # Only the owner of the Transit Gateway can set these. For a shared
  # one, the accepter below does.
  transit_gateway_default_route_table_association = (
    local.cross_account ? null : false
  )
  transit_gateway_default_route_table_propagation = (
    local.cross_account ? null : false
  )

  tags = {
    Name = "tfaws-${var.environment}"
  }
}

# Accepted in the network account. Attachments from the same account need
# no acceptance.
resource "aws_ec2_transit_gateway_vpc_attachment_accepter" "this" {
  count    = local.cross_account ? 1 : 0
  provider = aws.network

  transit_gateway_attachment_id = (
    aws_ec2_transit_gateway_vpc_attachment.this.id
  )

  transit_gateway_default_route_table_association = false
  transit_gateway_default_route_table_propagation = false

  tags = {
    Name = "tfaws-${var.environment}"
  }
}

# Where this VPC can send traffic.
resource "aws_ec2_transit_gateway_route_table_association" "this" {
  provider = aws.network

  transit_gateway_attachment_id = local.attachment_id
  transit_gateway_route_table_id = (
    data.aws_ec2_transit_gateway_route_table.this[var.route_table].id
  )
}

# Who can reach this VPC.
resource "aws_ec2_transit_gateway_route_table_propagation" "this" {
  for_each = var.propagate_to
  provider = aws.network

  transit_gateway_attachment_id = local.attachment_id
  transit_gateway_route_table_id = (
    data.aws_ec2_transit_gateway_route_table.this[each.key].id
  )
}
