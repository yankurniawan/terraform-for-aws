output "plan_role_arn" {
  description = "Set as the PLAN_ROLE_ARN repository variable."
  value       = aws_iam_role.plan.arn
}

output "environments" {
  description = <<-EOT
    For each GitHub environment: the branch to allow under deployment
    branches, and the ARN to set as its APPLY_ROLE_ARN variable.
  EOT
  value = {
    for name, e in var.environments : name => {
      branch         = e.branch
      apply_role_arn = aws_iam_role.apply[name].arn
    }
  }
}

output "github_subjects" {
  description = "Start of the subject claims the roles accept."
  value       = local.github_subjects
}
