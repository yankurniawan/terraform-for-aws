output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.main.id
}

output "vpc_cidr_block" {
  description = "IPv4 range of the VPC."
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = [for s in aws_subnet.public : s.id]
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = [for s in aws_subnet.private : s.id]
}

output "database_subnet_ids" {
  description = "IDs of the database subnets."
  value       = [for s in aws_subnet.database : s.id]
}

output "nat_public_ips" {
  description = "Public IP addresses that private subnets use for outbound traffic."
  value = flatten([
    for gw in aws_nat_gateway.regional : [
      for addr in gw.regional_nat_gateway_address : addr.public_ip
    ]
  ])
}
