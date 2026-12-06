# S3 gateway endpoint for the private subnets, with the default allow-all
# policy, because AWS services such as ECR keep data in AWS-owned buckets.
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [for rt in aws_route_table.private : rt.id]

  tags = {
    Name = "${var.name}-s3"
  }
}

data "aws_caller_identity" "current" {}

# Only buckets in this account are reachable from the database tier.
data "aws_iam_policy_document" "s3_database" {
  statement {
    sid       = "OwnAccountBucketsOnly"
    actions   = ["s3:*"]
    resources = ["*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:ResourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

# A separate S3 gateway endpoint for the database tier, with the policy.
resource "aws_vpc_endpoint" "s3_database" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.database.id]
  policy            = data.aws_iam_policy_document.s3_database.json

  tags = {
    Name = "${var.name}-s3-database"
  }
}
