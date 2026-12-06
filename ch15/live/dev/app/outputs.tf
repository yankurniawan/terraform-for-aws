output "security_group_id" {
  description = "Security group for the application."
  value       = module.app.security_group_id
}

output "private_subnet_ids" {
  description = "Private subnets, read from the network stack."
  value       = module.app.private_subnet_ids
}
