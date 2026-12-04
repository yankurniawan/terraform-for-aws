# Trust tokens issued by GitHub Actions (once per account).
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

locals {
  # GitHub identifies a repository by name, or by name and immutable ID.
  github_subjects = [
    "repo:${var.github_org}/${var.github_repo}",
    format("repo:%s@%d/%s@%d", var.github_org, var.github_owner_id,
    var.github_repo, var.github_repo_id),
  ]
}

data "aws_iam_policy_document" "github_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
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
        for s in local.github_subjects :
        ["${s}:pull_request", "${s}:ref:refs/heads/main"]
      ])
    }
  }
}

resource "aws_iam_role" "github_plan" {
  name                 = "tfaws-github-plan"
  description          = "Assumed by GitHub Actions to run terraform plan"
  assume_role_policy   = data.aws_iam_policy_document.github_trust.json
  max_session_duration = 3600
}

resource "aws_iam_role_policy_attachment" "github_plan_read_only" {
  role       = aws_iam_role.github_plan.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}
