data "aws_caller_identity" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id
}

# Things for the application to read.
resource "aws_s3_bucket" "assets" {
  bucket_prefix = "tfaws-app-assets-"
}

resource "aws_ssm_parameter" "greeting" {
  name  = "/tfaws/app/greeting"
  type  = "String"
  value = "Hello from Parameter Store"
}

# Who can assume the role: ECS tasks in this account.
data "aws_iam_policy_document" "ecs_tasks_trust" {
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

resource "aws_iam_role" "app_task" {
  name               = "tfaws-app-task"
  description        = "Role assumed by the application's ECS tasks"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_trust.json
}

# What the role can do: read config and assets.
data "aws_iam_policy_document" "app_task" {
  statement {
    sid     = "ReadConfig"
    actions = ["ssm:GetParameter", "ssm:GetParametersByPath"]
    resources = [
      # The path itself, for GetParametersByPath, and everything under it.
      "arn:aws:ssm:${var.region}:${local.account_id}:parameter/tfaws/app",
      "arn:aws:ssm:${var.region}:${local.account_id}:parameter/tfaws/app/*",
    ]
  }

  statement {
    sid       = "ReadAssets"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.assets.arn}/*"]
  }
}

resource "aws_iam_policy" "app_task" {
  name        = "tfaws-app-task"
  description = "Read app configuration and assets"
  policy      = data.aws_iam_policy_document.app_task.json
}

resource "aws_iam_role_policy_attachment" "app_task" {
  role       = aws_iam_role.app_task.name
  policy_arn = aws_iam_policy.app_task.arn
}

# An inline policy that only makes sense for this role.
data "aws_iam_policy_document" "write_logs" {
  statement {
    actions = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = [
      "arn:aws:logs:${var.region}:${local.account_id}:log-group:/tfaws/app:*",
    ]
  }
}

resource "aws_iam_role_policy" "app_task_logs" {
  name   = "write-logs"
  role   = aws_iam_role.app_task.id
  policy = data.aws_iam_policy_document.write_logs.json
}

# Remove anything attached to the role that isn't in this code.
resource "aws_iam_role_policy_attachments_exclusive" "app_task" {
  role_name   = aws_iam_role.app_task.name
  policy_arns = [aws_iam_policy.app_task.arn]
}

resource "aws_iam_role_policies_exclusive" "app_task" {
  role_name    = aws_iam_role.app_task.name
  policy_names = [aws_iam_role_policy.app_task_logs.name]
}
