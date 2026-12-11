# Copy this file into ch16/ch16-organization, then add an entry for it
# to local.scps in scps.tf:
#
#   encryption = {
#     description = "No unencrypted volumes or databases"
#     policy      = data.aws_iam_policy_document.encryption.json
#     targets     = ["Workloads", "Sandbox"]
#   }

data "aws_iam_policy_document" "encryption" {
  # Catches requests that explicitly ask for an unencrypted volume.
  # Account-level EBS encryption by default covers the rest.
  statement {
    sid       = "DenyUnencryptedVolumes"
    effect    = "Deny"
    actions   = ["ec2:CreateVolume"]
    resources = ["*"]

    condition {
      test     = "Bool"
      variable = "ec2:Encrypted"
      values   = ["false"]
    }
  }

  statement {
    sid    = "DenyUnencryptedDatabases"
    effect = "Deny"
    actions = [
      "rds:CreateDBCluster",
      "rds:CreateDBInstance",
    ]
    resources = ["*"]

    condition {
      test     = "Bool"
      variable = "rds:StorageEncrypted"
      values   = ["false"]
    }
  }

  # Only the deploy role, and the administrator role that is used when
  # the pipeline can't be, may schedule a key for deletion.
  statement {
    sid       = "ProtectKmsKeys"
    effect    = "Deny"
    actions   = ["kms:ScheduleKeyDeletion"]
    resources = ["*"]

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
