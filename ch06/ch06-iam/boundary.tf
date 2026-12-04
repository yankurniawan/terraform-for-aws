# The most any delegated workload role may ever do.
data "aws_iam_policy_document" "boundary" {
  statement {
    sid = "AllowAppServices"
    actions = [
      "s3:*", "dynamodb:*", "sqs:*", "sns:*",
      "ssm:GetParameter*", "logs:*", "xray:*",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "DenyIam"
    effect    = "Deny"
    actions   = ["iam:*"]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "boundary" {
  name   = "tfaws-workload-boundary"
  policy = data.aws_iam_policy_document.boundary.json
}
