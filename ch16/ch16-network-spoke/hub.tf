# Look the hub up by name, in the network account. A Transit Gateway shared
# through RAM is visible from the workload account too, but its route
# tables aren't.
data "aws_ec2_transit_gateway" "hub" {
  provider = aws.network

  filter {
    name   = "tag:Name"
    values = [var.hub_name]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

data "aws_ec2_transit_gateway_route_table" "this" {
  for_each = setunion([var.route_table], var.propagate_to)
  provider = aws.network

  filter {
    name   = "transit-gateway-id"
    values = [data.aws_ec2_transit_gateway.hub.id]
  }

  filter {
    name   = "tag:Name"
    values = ["${var.hub_name}-${each.key}"]
  }
}
