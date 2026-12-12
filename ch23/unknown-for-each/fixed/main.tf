# Keys we choose are known at plan time; values may be unknown.
locals {
  log_buckets = toset(["access", "audit"])
}

resource "aws_s3_bucket" "logs" {
  for_each      = local.log_buckets
  bucket_prefix = "tfaws-ch23-${each.key}-"
}

resource "aws_s3_bucket_public_access_block" "logs" {
  for_each = aws_s3_bucket.logs

  bucket                  = each.value.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
