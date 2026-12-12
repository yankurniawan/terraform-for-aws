# Copy this file into ch16/ch16-organization, then add an entry for it
# to local.scps in scps.tf. Attach it to the Sandbox OU first, and widen
# the targets once you've tested it there:
#
#   terraform-resources = {
#     description = "Only Terraform changes Terraform's resources"
#     policy      = data.aws_iam_policy_document.terraform_resources.json
#     targets     = ["Sandbox"]
#   }

data "aws_iam_policy_document" "terraform_resources" {
  statement {
    sid    = "OnlyTerraformChangesTerraformResources"
    effect = "Deny"
    # Changes to resources, not their use: applications still read
    # their parameters, write their logs and use their queues.
    actions = [
      "ec2:AuthorizeSecurityGroup*",
      "ec2:RevokeSecurityGroup*",
      "ec2:Modify*",
      "ec2:Delete*",
      "ec2:CreateTags",
      "ec2:DeleteTags",
      "logs:PutRetentionPolicy",
      "logs:DeleteRetentionPolicy",
      "logs:DeleteLogGroup",
      "logs:TagResource",
      "logs:TagLogGroup",
      "logs:UntagResource",
      "logs:UntagLogGroup",
      "ssm:PutParameter",
      "ssm:DeleteParameter*",
      "ssm:AddTagsToResource",
      "ssm:RemoveTagsFromResource",
      "sqs:SetQueueAttributes",
      "sqs:DeleteQueue",
      "sqs:TagQueue",
      "sqs:UntagQueue",
    ]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/ManagedBy"
      values   = ["terraform"]
    }

    condition {
      test     = "ArnNotLike"
      variable = "aws:PrincipalArn"
      values = [
        "arn:aws:iam::*:role/${var.deploy_role_name}",
        "arn:aws:iam::*:role/tfaws-ci-apply-*",
        "arn:aws:iam::*:role/tfaws-ci-test",
        "arn:aws:iam::*:role/${var.admin_role_name}",
      ]
    }
  }
}
