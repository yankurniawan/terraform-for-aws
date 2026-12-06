output "role_arn" {
  description = "ARN to put in the provider's assume_role block."
  value       = aws_iam_role.deploy.arn
}
