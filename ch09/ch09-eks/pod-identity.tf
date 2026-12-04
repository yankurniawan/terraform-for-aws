data "aws_caller_identity" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id

  retail_parameters_arn = join(":", [
    "arn:aws:ssm",
    var.region,
    local.account_id,
    "parameter/${var.name}/retail",
  ])
}

# An IAM role for the catalog service account, delivered by EKS Pod Identity.
data "aws_iam_policy_document" "pod_trust" {
  statement {
    actions = ["sts:AssumeRole", "sts:TagSession"]

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }
  }
}

resource "aws_iam_role" "catalog" {
  name               = "${var.name}-retail-catalog"
  assume_role_policy = data.aws_iam_policy_document.pod_trust.json
}

data "aws_iam_policy_document" "catalog" {
  statement {
    actions = ["ssm:GetParameter", "ssm:GetParametersByPath"]
    resources = [
      local.retail_parameters_arn,        # the path, for GetParametersByPath
      "${local.retail_parameters_arn}/*", # each parameter, for GetParameter
    ]
  }
}

resource "aws_iam_role_policy" "catalog" {
  name   = "read-retail-parameters"
  role   = aws_iam_role.catalog.id
  policy = data.aws_iam_policy_document.catalog.json
}

resource "aws_eks_pod_identity_association" "catalog" {
  cluster_name    = aws_eks_cluster.main.name
  namespace       = "retail"
  service_account = "catalog"
  role_arn        = aws_iam_role.catalog.arn
}
