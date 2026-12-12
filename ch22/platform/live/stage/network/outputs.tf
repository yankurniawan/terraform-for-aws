output "vpc_id" {
  description = "ID of the VPC."
  value       = module.network.vpc_id
}

output "nat_mode" {
  description = "How private subnets reach the internet."
  value       = module.network.nat_mode
}
