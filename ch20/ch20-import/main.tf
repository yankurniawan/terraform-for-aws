# The log groups found by the query that this stack will own.
locals {
  legacy_log_groups = toset([
    "/tfaws/old/orders",
    "/tfaws/old/payments",
    "/tfaws/old/shipping",
  ])
}

import {
  for_each = local.legacy_log_groups

  to = aws_cloudwatch_log_group.legacy[each.key]
  identity = {
    name = each.key
  }
}

resource "aws_cloudwatch_log_group" "legacy" {
  for_each = local.legacy_log_groups

  name              = each.key
  retention_in_days = 30
}
