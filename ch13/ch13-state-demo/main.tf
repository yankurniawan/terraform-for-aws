locals {
  settings = {
    "log-level" = "info"
    "page-size" = "20"
  }
}

# Ordinary settings. Their values are stored in state, which is fine.
resource "aws_ssm_parameter" "setting" {
  for_each = local.settings

  name  = "/${var.name}/demo/${each.key}"
  type  = "String"
  value = each.value
}

# A secret that never touches the state file or the plan.
ephemeral "random_password" "api_key" {
  length  = 32
  special = false
}

resource "aws_ssm_parameter" "api_key" {
  name = "/${var.name}/demo/api-key"
  type = "SecureString"

  value_wo         = ephemeral.random_password.api_key.result
  value_wo_version = var.api_key_version
}
