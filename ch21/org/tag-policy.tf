# Copy this file into ch16/ch16-organization. Tag policies must be
# enabled for the organization first, once:
#
#   aws organizations enable-policy-type --policy-type TAG_POLICY \
#     --root-id "$(aws organizations list-roots \
#       --query 'Roots[0].Id' --output text)"

resource "aws_organizations_policy" "tags" {
  name        = "required-tags"
  description = "Tags every workload resource needs for cost allocation"
  type        = "TAG_POLICY"

  content = jsonencode({
    tags = {
      Environment = {
        tag_key   = { "@@assign" = "Environment" }
        tag_value = { "@@assign" = ["dev", "stage", "prod", "shared"] }
        report_required_tag_for = {
          "@@assign" = local.tagged_resource_types
        }
      }
      Owner = {
        tag_key = { "@@assign" = "Owner" }
        report_required_tag_for = {
          "@@assign" = local.tagged_resource_types
        }
      }
      Project = {
        tag_key = { "@@assign" = "Project" }
        report_required_tag_for = {
          "@@assign" = local.tagged_resource_types
        }
      }
    }
  })
}

locals {
  # The resource types that cost the most in this book.
  tagged_resource_types = [
    "ec2:instance",
    "ec2:natgateway",
    "ec2:volume",
    "logs:log-group",
    "rds:cluster",
    "s3:bucket",
  ]
}

resource "aws_organizations_policy_attachment" "tags" {
  for_each = toset(["Workloads", "Sandbox"])

  policy_id = aws_organizations_policy.tags.id
  target_id = local.ous[each.key]
}
