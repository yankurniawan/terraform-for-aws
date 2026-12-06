output "ou_ids" {
  description = "IDs of the organizational units, by name."
  value       = local.ous
}

output "account_ids" {
  description = "IDs of the accounts created here, by name."
  value       = { for k, v in aws_organizations_account.this : k => v.id }
}
