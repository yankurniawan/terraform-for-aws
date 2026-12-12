output "url" {
  description = "Address of the store."
  value       = module.app.url
}

output "cluster_name" {
  description = "Name of the ECS cluster."
  value       = module.app.cluster_name
}
