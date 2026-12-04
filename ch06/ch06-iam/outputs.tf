output "app_task_role_arn" {
  description = "ARN of the application task role."
  value       = aws_iam_role.app_task.arn
}

output "boundary_policy_arn" {
  description = "ARN of the workload permissions boundary."
  value       = aws_iam_policy.boundary.arn
}

output "github_plan_role_arn" {
  description = "ARN of the role GitHub Actions assumes to run terraform plan."
  value       = aws_iam_role.github_plan.arn
}
