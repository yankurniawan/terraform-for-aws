locals {
  state_bucket_arn = "arn:aws:s3:::${var.state_bucket}"

  # Which state each role may use, and what it may do with it. The plan
  # role reads every environment's state; each apply role reads and
  # writes only its own.
  state_access = merge(
    {
      plan = {
        actions  = ["s3:GetObject"]
        prefixes = [for e in var.environments : e.state_prefix]
      }
    },
    {
      for name, e in var.environments : name => {
        actions  = ["s3:GetObject", "s3:PutObject"]
        prefixes = [e.state_prefix]
      }
    },
  )
}

data "aws_iam_policy_document" "state" {
  for_each = local.state_access

  statement {
    actions   = ["s3:ListBucket"]
    resources = [local.state_bucket_arn]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = [for p in each.value.prefixes : "${p}*"]
    }
  }

  statement {
    actions = each.value.actions
    resources = [
      for p in each.value.prefixes : "${local.state_bucket_arn}/${p}*"
    ]
  }

  # Locking needs to create and delete the .tflock file next to the state.
  statement {
    actions = ["s3:PutObject", "s3:DeleteObject"]
    resources = [
      for p in each.value.prefixes :
      "${local.state_bucket_arn}/${p}*.tflock"
    ]
  }
}
