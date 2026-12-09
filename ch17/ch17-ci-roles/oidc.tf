# One GitHub OIDC provider per account. Reuse an existing one if you have it.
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

  # GitHub identifies a repository by name, or by name and immutable ID,
  # as in Chapter 6.
  github_subjects = [
    "repo:${var.github_org}/${var.github_repo}",
    format("repo:%s@%d/%s@%d", var.github_org, var.github_owner_id,
    var.github_repo, var.github_repo_id),
  ]
}
