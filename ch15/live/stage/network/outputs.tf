output "vpc_id" {
  description = "ID of the VPC."
  value       = module.network.vpc_id
}

output "parameter_path" {
  description = "SSM path where the network's IDs are published."
  value       = module.network.parameter_path
}
