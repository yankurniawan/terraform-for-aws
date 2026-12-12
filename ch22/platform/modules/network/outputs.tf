output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = aws_subnet.private[*].id
}

output "nat_mode" {
  description = "How private subnets reach the internet."
  value       = var.nat_mode
}

output "parameter_path" {
  description = "SSM path where the network's IDs are published."
  value       = var.parameter_path
}
