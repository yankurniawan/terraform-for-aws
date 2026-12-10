# A role for the integration tests, in the sandbox account. Only jobs in
# the repository's sandbox environment can assume it.

resource "aws_iam_openid_connect_provider" "github" {
  count = var.oidc_provider_arn == null ? 1 : 0

  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

locals {
  oidc_provider_arn = coalesce(
    var.oidc_provider_arn,
    one(aws_iam_openid_connect_provider.github[*].arn),
  )

  # Both subject formats, as in Chapters 6 and 17.
  github_subjects = [
    "repo:${var.github_org}/${var.github_repo}",
    format("repo:%s@%d/%s@%d", var.github_org, var.github_owner_id,
    var.github_repo, var.github_repo_id),
  ]
}

data "aws_iam_policy_document" "trust" {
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
      # Written out, not built with for, so that scanners such as Checkov
      # can see that each subject names the repository.
      values = [
        "${local.github_subjects[0]}:environment:sandbox",
        "${local.github_subjects[1]}:environment:sandbox",
      ]
    }
  }
}

resource "aws_iam_role" "test" {
  name                 = "tfaws-ci-test"
  description          = "Runs integration tests from GitHub Actions"
  assume_role_policy   = data.aws_iam_policy_document.trust.json
  max_session_duration = 3600
}

# What the network module's tests create and read: VPC resources and
# SSM parameters. Nothing else, even in a sandbox.
data "aws_iam_policy_document" "test" {
  # The VPC and what's in it. Most EC2 create actions can't name a
  # resource that doesn't exist yet, so these stay on "*".
  #checkov:skip=CKV_AWS_111:EC2 create actions can't be scoped; sandbox only
  #checkov:skip=CKV_AWS_356:EC2 create actions can't be scoped; sandbox only
  statement {
    sid = "NetworkResources"
    actions = [
      "ec2:Describe*",
      "ec2:CreateVpc",
      "ec2:DeleteVpc",
      "ec2:ModifyVpcAttribute",
      "ec2:*Subnet*",
      "ec2:*RouteTable*",
      "ec2:*Route",
      "ec2:*InternetGateway*",
      "ec2:*SecurityGroup*",
      "ec2:CreateTags",
      "ec2:DeleteTags",
    ]
    resources = ["*"]
  }

  # Only the parameters the tests publish, under /tfaws/.
  statement {
    sid = "TestParameters"
    actions = [
      "ssm:PutParameter",
      "ssm:GetParameter",
      "ssm:GetParameters",
      "ssm:GetParametersByPath",
      "ssm:DeleteParameter",
      "ssm:AddTagsToResource",
      "ssm:RemoveTagsFromResource",
      "ssm:ListTagsForResource",
    ]
    resources = ["arn:aws:ssm:*:*:parameter/tfaws/*"]
  }

  # Can't be limited to a path; it returns metadata, not values.
  statement {
    sid       = "DescribeParameters"
    actions   = ["ssm:DescribeParameters"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "test" {
  name   = "network-tests"
  role   = aws_iam_role.test.id
  policy = data.aws_iam_policy_document.test.json
}
