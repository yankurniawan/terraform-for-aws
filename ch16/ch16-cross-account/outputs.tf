output "deployed_as" {
  description = "The identity Terraform used in the target account."
  value       = data.aws_caller_identity.current.arn
}
