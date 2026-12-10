# ----- Baseline: applies to every OU

data "aws_iam_policy_document" "baseline" {
  statement {
    sid       = "DenyLeavingTheOrganization"
    effect    = "Deny"
    actions   = ["organizations:LeaveOrganization"]
    resources = ["*"]
  }

  # Only the deploy role itself, and the administrator role that creates
  # it, may create or change either role.
  statement {
    sid    = "ProtectDeployRole"
    effect = "Deny"
    actions = [
      "iam:AttachRolePolicy",
      "iam:CreateRole",
      "iam:DeleteRole",
      "iam:DeleteRolePermissionsBoundary",
      "iam:DeleteRolePolicy",
      "iam:DetachRolePolicy",
      "iam:PutRolePermissionsBoundary",
      "iam:PutRolePolicy",
      "iam:TagRole",
      "iam:UntagRole",
      "iam:UpdateAssumeRolePolicy",
      "iam:UpdateRole",
    ]
    resources = [
      "arn:aws:iam::*:role/${var.deploy_role_name}",
      "arn:aws:iam::*:role/${var.admin_role_name}",
    ]

    condition {
      test     = "ArnNotLike"
      variable = "aws:PrincipalArn"
      values = [
        "arn:aws:iam::*:role/${var.deploy_role_name}",
        "arn:aws:iam::*:role/${var.admin_role_name}",
      ]
    }
  }
}

# ----- Workloads and Sandbox: approved regions only, no root user

data "aws_iam_policy_document" "regions" {
  statement {
    sid    = "DenyOutsideApprovedRegions"
    effect = "Deny"

    # Global services are served from us-east-1 and must stay reachable.
    # A shortened version of AWS's example policy for denying regions.
    not_actions = [
      "cloudfront:*",
      "iam:*",
      "organizations:*",
      "route53:*",
      "sts:*",
      "support:*",
    ]
    resources = ["*"]

    condition {
      test     = "StringNotEquals"
      variable = "aws:RequestedRegion"
      values   = var.allowed_regions
    }
  }
}

data "aws_iam_policy_document" "deny_root" {
  statement {
    sid       = "DenyRootUser"
    effect    = "Deny"
    actions   = ["*"]
    resources = ["*"]

    condition {
      test     = "StringLike"
      variable = "aws:PrincipalArn"
      values   = ["arn:aws:iam::*:root"]
    }

    # Still allow task-scoped root sessions from centralised root access.
    condition {
      test     = "Null"
      variable = "aws:AssumedRoot"
      values   = ["true"]
    }
  }
}

# ----- Security: only administrators may delete the log archive

data "aws_iam_policy_document" "protect_logs" {
  statement {
    sid    = "ProtectLogArchive"
    effect = "Deny"
    actions = [
      "s3:DeleteBucket",
      "s3:DeleteBucketPolicy",
      "s3:DeleteObject",
      "s3:DeleteObjectVersion",
    ]
    resources = [
      "arn:aws:s3:::${var.log_bucket_prefix}-*",
      "arn:aws:s3:::${var.log_bucket_prefix}-*/*",
    ]

    condition {
      test     = "ArnNotLike"
      variable = "aws:PrincipalArn"
      values   = ["arn:aws:iam::*:role/${var.admin_role_name}"]
    }
  }
}

locals {
  scps = {
    baseline = {
      description = "Guardrails for every account"
      policy      = data.aws_iam_policy_document.baseline.json
      targets     = ["Security", "Infrastructure", "Workloads", "Sandbox"]
    }
    regions = {
      description = "Only approved regions"
      policy      = data.aws_iam_policy_document.regions.json
      targets     = ["Workloads", "Sandbox"]
    }
    deny-root = {
      description = "No use of the root user"
      policy      = data.aws_iam_policy_document.deny_root.json
      targets     = ["Workloads", "Sandbox"]
    }
    protect-logs = {
      description = "Only administrators may delete the log archive"
      policy      = data.aws_iam_policy_document.protect_logs.json
      targets     = ["Security"]
    }
  }

  # One entry per policy and OU, such as "regions/Workloads".
  scp_attachments = merge([
    for name, scp in local.scps : {
      for ou in scp.targets : "${name}/${ou}" => {
        policy = name
        ou     = ou
      }
    }
  ]...)
}

resource "aws_organizations_policy" "scp" {
  for_each = local.scps

  name        = each.key
  description = each.value.description
  type        = "SERVICE_CONTROL_POLICY"
  content     = each.value.policy
}

resource "aws_organizations_policy_attachment" "scp" {
  for_each = local.scp_attachments

  policy_id = aws_organizations_policy.scp[each.value.policy].id
  target_id = local.ous[each.value.ou]
}
