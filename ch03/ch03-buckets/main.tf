locals {
  name_prefix = "${var.project}-${var.environment}"

  common_tags = {
    Project     = var.project
    Environment = var.environment
  }
}

resource "aws_s3_bucket" "this" {
  for_each = var.buckets

  bucket_prefix = "${local.name_prefix}-${each.key}-"
  tags          = merge(local.common_tags, { Purpose = each.key })
}

resource "aws_s3_bucket_versioning" "this" {
  for_each = { for name, cfg in var.buckets : name => cfg if cfg.versioning }

  bucket = aws_s3_bucket.this[each.key].id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "this" {
  for_each = {
    for name, cfg in var.buckets : name => cfg
    if cfg.expiration_days != null
  }

  bucket = aws_s3_bucket.this[each.key].id

  rule {
    id     = "expire-objects"
    status = "Enabled"

    filter {}

    expiration {
      days = each.value.expiration_days
    }

    # On a versioned bucket, expiration only adds a delete marker.
    # This removes the old versions too.
    noncurrent_version_expiration {
      noncurrent_days = each.value.expiration_days
    }
  }
}
