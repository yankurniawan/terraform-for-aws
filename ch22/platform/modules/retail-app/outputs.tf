output "url" {
  description = "Address of the store."
  value = format(
    "%s://%s", local.https ? "https" : "http", aws_lb.this.dns_name
  )
}

output "cluster_name" {
  description = "Name of the ECS cluster."
  value       = aws_ecs_cluster.this.name
}

output "services" {
  description = "Names of the ECS services."
  value = [
    for m in [module.ui, module.catalog, module.carts, module.orders,
    module.checkout] : m.service_name
  ]
}
