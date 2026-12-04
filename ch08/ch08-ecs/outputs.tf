output "retail_url" {
  description = "URL of the Retail Store UI."
  value       = "http://${aws_lb.main.dns_name}"
}

output "podinfo_url" {
  description = "URL of podinfo."
  value       = "http://${aws_lb.main.dns_name}:8080"
}

output "cluster_name" {
  description = "Name of the ECS cluster."
  value       = aws_ecs_cluster.main.name
}

output "ecr_repository_url" {
  description = "URL to push your own images to."
  value       = aws_ecr_repository.app.repository_url
}
