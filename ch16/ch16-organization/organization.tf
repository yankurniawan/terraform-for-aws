# The organisation itself is created once, in the console or with the CLI.
# This configuration manages what goes inside it.
data "aws_organizations_organization" "this" {}

locals {
  root_id = data.aws_organizations_organization.this.roots[0].id
}
