# The task role of an ECS service that reads its secrets with the SDK.
data "aws_iam_policy_document" "app_trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }
  }
}

resource "aws_iam_role" "app" {
  name               = "${var.name}-app"
  assume_role_policy = data.aws_iam_policy_document.app_trust.json
}

# Read these two secrets, and nothing else. The key policy allows the
# matching kms:Decrypt, so this policy doesn't need to.
data "aws_iam_policy_document" "app_secrets" {
  statement {
    actions = ["secretsmanager:GetSecretValue"]
    resources = [
      aws_secretsmanager_secret.signing_key.arn,
      aws_secretsmanager_secret.payment_api_key.arn,
    ]
  }
}

resource "aws_iam_role_policy" "app_secrets" {
  name   = "read-secrets"
  role   = aws_iam_role.app.id
  policy = data.aws_iam_policy_document.app_secrets.json
}
