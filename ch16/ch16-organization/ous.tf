resource "aws_organizations_organizational_unit" "top" {
  for_each = toset(["Security", "Infrastructure", "Workloads", "Sandbox"])

  name      = each.value
  parent_id = local.root_id
}

resource "aws_organizations_organizational_unit" "workloads" {
  for_each = toset(["Prod", "NonProd"])

  name      = each.value
  parent_id = aws_organizations_organizational_unit.top["Workloads"].id
}

locals {
  # Every OU by name, for attaching policies and placing accounts.
  ous = merge(
    { for k, v in aws_organizations_organizational_unit.top : k => v.id },
    { for k, v in aws_organizations_organizational_unit.workloads : k => v.id },
  )
}
