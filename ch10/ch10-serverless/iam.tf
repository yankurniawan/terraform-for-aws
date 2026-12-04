data "aws_iam_policy_document" "lambda_trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

# One role per function, so each gets only the permissions it needs.
resource "aws_iam_role" "function" {
  for_each = local.functions

  name               = "${var.name}-orders-${each.key}"
  assume_role_policy = data.aws_iam_policy_document.lambda_trust.json
}

# Every function may write to its own log group, and nothing else.
data "aws_iam_policy_document" "logs" {
  for_each = local.functions

  statement {
    actions = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = [
      "${aws_cloudwatch_log_group.function[each.key].arn}:*",
    ]
  }
}

resource "aws_iam_role_policy" "logs" {
  for_each = local.functions

  name   = "logs"
  role   = aws_iam_role.function[each.key].id
  policy = data.aws_iam_policy_document.logs[each.key].json
}

# The API function publishes events to the orders bus.
data "aws_iam_policy_document" "api" {
  statement {
    actions   = ["events:PutEvents"]
    resources = [aws_cloudwatch_event_bus.orders.arn]
  }
}

# The worker reads and deletes messages from the orders queue.
data "aws_iam_policy_document" "worker" {
  statement {
    actions = [
      "sqs:ReceiveMessage",
      "sqs:DeleteMessage",
      "sqs:GetQueueAttributes",
    ]
    resources = [aws_sqs_queue.orders.arn]
  }
}

resource "aws_iam_role_policy" "function" {
  for_each = local.functions

  name   = "app"
  role   = aws_iam_role.function[each.key].id
  policy = each.value.policy
}
