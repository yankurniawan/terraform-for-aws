output "key_arn" {
  description = "KMS key that encrypts the secrets."
  value       = aws_kms_key.secrets.arn
}

output "signing_key_secret_arn" {
  description = "Secret holding the generated signing key."
  value       = aws_secretsmanager_secret.signing_key.arn
}

output "payment_api_key_secret_name" {
  description = "Secret to store the payment provider's API key in."
  value       = aws_secretsmanager_secret.payment_api_key.name
}

output "app_role_arn" {
  description = "Task role that can read both secrets."
  value       = aws_iam_role.app.arn
}
