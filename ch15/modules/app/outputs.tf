output "security_group_id" {
  description = "Security group for the application."
  value       = aws_security_group.app.id
}

output "private_subnet_ids" {
  description = "Private subnets, read from the network stack."
  value       = local.private_subnet_ids
}
