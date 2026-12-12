output "service_name" {
  description = "Name of the ECS service."
  value       = aws_ecs_service.this.name
}

output "task_role_name" {
  description = "Name of the task role, to attach more permissions."
  value       = aws_iam_role.task.name
}
