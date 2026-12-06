output "parameter_names" {
  description = "Names of the parameters this configuration manages."
  value = concat(
    [for p in aws_ssm_parameter.setting : p.name],
    [aws_ssm_parameter.api_key.name],
  )
}
