# Physical IDs from list-resources.sh. Delete this file after the
# import has been applied.
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  queue_base = join("/", [
    "https://sqs.${data.aws_region.current.region}.amazonaws.com",
    data.aws_caller_identity.current.account_id,
  ])
}

import {
  to = aws_sqs_queue.orders_dlq
  id = "${local.queue_base}/tfaws-legacy-orders-dlq"
}

import {
  to = aws_sqs_queue.orders
  id = "${local.queue_base}/tfaws-legacy-orders"
}

import {
  to = aws_dynamodb_table.orders
  id = "tfaws-legacy-orders"
}
