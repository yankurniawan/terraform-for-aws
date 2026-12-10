# ----- Plan role: pull requests, production plans on main, and
#       scheduled jobs, which run on the default branch, dev

data "aws_iam_policy_document" "plan_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values = flatten([
        for s in local.github_subjects : [
          "${s}:pull_request",
          "${s}:ref:refs/heads/main",
          "${s}:ref:refs/heads/dev",
        ]
      ])
    }
  }
}

resource "aws_iam_role" "plan" {
  name                 = "tfaws-ci-plan"
  description          = "Runs terraform plan from GitHub Actions"
  assume_role_policy   = data.aws_iam_policy_document.plan_trust.json
  max_session_duration = 3600
}

resource "aws_iam_role_policy_attachment" "plan_read_only" {
  role       = aws_iam_role.plan.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

# ReadOnlyAccess can read every object in every bucket, and the plan
# role trusts pull requests from any branch. Deny object reads outside
# the pipeline's state, which wins over the allow in ReadOnlyAccess.
# local.state_bucket_arn is defined in state.tf, with the state policies.
data "aws_iam_policy_document" "plan_limits" {
  statement {
    sid     = "OnlyReadPipelineState"
    effect  = "Deny"
    actions = ["s3:GetObject", "s3:GetObjectVersion"]
    not_resources = [
      for e in var.environments :
      "${local.state_bucket_arn}/${e.state_prefix}*"
    ]
  }
}

resource "aws_iam_role_policy" "plan_limits" {
  name   = "plan-limits"
  role   = aws_iam_role.plan.id
  policy = data.aws_iam_policy_document.plan_limits.json
}

resource "aws_iam_role_policy" "plan_state" {
  name   = "terraform-state"
  role   = aws_iam_role.plan.id
  policy = data.aws_iam_policy_document.state["plan"].json
}

# ----- Apply roles: one per environment, only for jobs in that
#       GitHub environment

data "aws_iam_policy_document" "apply_trust" {
  for_each = var.environments

  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        for s in local.github_subjects : "${s}:environment:${each.key}"
      ]
    }
  }
}

resource "aws_iam_role" "apply" {
  for_each = var.environments

  name                 = "tfaws-ci-apply-${each.key}"
  description          = "Runs terraform apply for ${each.key}"
  assume_role_policy   = data.aws_iam_policy_document.apply_trust[each.key].json
  max_session_duration = 3600
}

# In a single account, the apply roles change resources directly. With
# an account per environment, create each role in its own account, or
# give it sts:AssumeRole on that account's terraform-deploy role from
# Chapter 16 instead.
resource "aws_iam_role_policy_attachment" "apply_admin" {
  for_each = var.environments

  role       = aws_iam_role.apply[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_iam_role_policy" "apply_state" {
  for_each = var.environments

  name   = "terraform-state"
  role   = aws_iam_role.apply[each.key].id
  policy = data.aws_iam_policy_document.state[each.key].json
}
