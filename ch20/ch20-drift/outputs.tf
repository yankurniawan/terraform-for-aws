output "security_group_id" {
  description = "Security group to add a rule to by hand."
  value       = aws_security_group.web.id
}

output "log_group_name" {
  description = "Log group to change by hand."
  value       = aws_cloudwatch_log_group.app.name
}

output "parameter_name" {
  description = "Parameter to delete by hand."
  value       = aws_ssm_parameter.log_level.name
}
