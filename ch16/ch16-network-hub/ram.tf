# Share the Transit Gateway with other accounts in the organisation.
# Requires sharing with AWS Organizations to be turned on in RAM, once.
resource "aws_ram_resource_share" "tgw" {
  count = length(var.share_with) > 0 ? 1 : 0

  name                      = var.name
  allow_external_principals = false
}

resource "aws_ram_resource_association" "tgw" {
  count = length(aws_ram_resource_share.tgw)

  resource_arn       = aws_ec2_transit_gateway.this.arn
  resource_share_arn = aws_ram_resource_share.tgw[0].arn
}

resource "aws_ram_principal_association" "tgw" {
  for_each = toset(var.share_with)

  principal          = each.value
  resource_share_arn = aws_ram_resource_share.tgw[0].arn
}
