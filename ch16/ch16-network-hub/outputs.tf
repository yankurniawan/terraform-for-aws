output "transit_gateway_id" {
  description = "ID of the Transit Gateway."
  value       = aws_ec2_transit_gateway.this.id
}

output "route_table_ids" {
  description = "IDs of the Transit Gateway route tables, by name."
  value = {
    for k, v in aws_ec2_transit_gateway_route_table.this : k => v.id
  }
}
