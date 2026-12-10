resource "aws_organizations_account" "this" {
  for_each = var.accounts

  name      = each.key
  email     = each.value.email
  parent_id = local.ous[each.value.ou]

  # Role that the management account can assume in the new account.
  role_name = var.admin_role_name

  # Close an account that leaves the map; removing it from the
  # organisation usually fails.
  close_on_deletion = true

  lifecycle {
    # AWS doesn't report role_name back, so ignore it after creation.
    ignore_changes = [role_name]
  }
}
