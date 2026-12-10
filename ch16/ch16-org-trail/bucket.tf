data "aws_organizations_organization" "this" {}

locals {
  bucket_name = join("-", [
    var.bucket_prefix, var.log_archive_account_id, var.region,
  ])

  # Built from known values: the bucket policy needs the trail's ARN, and
  # the trail can't be created until the bucket policy exists.
  trail_arn = join("", [
    "arn:aws:cloudtrail:${var.region}:${var.management_account_id}:",
    "trail/${var.trail_name}",
  ])
}

resource "aws_s3_bucket" "logs" {
  provider = aws.log_archive

  bucket        = local.bucket_name
  force_destroy = var.force_destroy
}

resource "aws_s3_bucket_public_access_block" "logs" {
  provider = aws.log_archive

  bucket                  = aws_s3_bucket.logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "logs" {
  provider = aws.log_archive

  bucket = aws_s3_bucket.logs.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "logs" {
  provider = aws.log_archive

  bucket = aws_s3_bucket.logs.id

  rule {
    id     = "expire-logs"
    status = "Enabled"

    filter {}

    expiration {
      days = var.retention_days
    }

    noncurrent_version_expiration {
      noncurrent_days = 30
    }
  }
}
