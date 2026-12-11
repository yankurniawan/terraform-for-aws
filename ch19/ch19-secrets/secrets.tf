# ----- 1. A secret Terraform generates. The value never reaches the
#          plan or the state file.

ephemeral "random_password" "signing_key" {
  length  = 48
  special = false
}

resource "aws_secretsmanager_secret" "signing_key" {
  name        = "${var.name}/app/signing-key"
  description = "Signs the app's session tokens."
  kms_key_id  = aws_kms_key.secrets.arn

  recovery_window_in_days = var.recovery_window_in_days
}

resource "aws_secretsmanager_secret_version" "signing_key" {
  secret_id = aws_secretsmanager_secret.signing_key.id

  secret_string_wo         = ephemeral.random_password.signing_key.result
  secret_string_wo_version = var.signing_key_version
}

# ----- 2. A secret from outside, such as a payment provider's API key.
#          Terraform creates the secret; a person stores the value.

resource "aws_secretsmanager_secret" "payment_api_key" {
  name        = "${var.name}/app/payment-api-key"
  description = "Payment provider API key. Store the value with the CLI."
  kms_key_id  = aws_kms_key.secrets.arn

  recovery_window_in_days = var.recovery_window_in_days
}
