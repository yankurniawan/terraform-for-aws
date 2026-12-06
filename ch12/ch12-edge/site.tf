locals {
  site_dir = "${path.module}/site"

  content_types = {
    html = "text/html"
    css  = "text/css"
    js   = "text/javascript"
    json = "application/json"
    txt  = "text/plain"
    png  = "image/png"
    jpg  = "image/jpeg"
    svg  = "image/svg+xml"
    ico  = "image/x-icon"
  }

  site_files = fileset(local.site_dir, "**")

  file_content_types = {
    for f in local.site_files : f => lookup(
      local.content_types,
      lower(reverse(split(".", f))[0]),
      "application/octet-stream",
    )
  }
}

# A private bucket. Only CloudFront can read it.
resource "aws_s3_bucket" "site" {
  bucket_prefix = "${var.name}-site-"

  # Safe here: the content is rebuilt from site/. Never on data you can't recreate.
  force_destroy = true
}

resource "aws_s3_bucket_ownership_controls" "site" {
  bucket = aws_s3_bucket.site.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "site" {
  bucket = aws_s3_bucket.site.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

data "aws_iam_policy_document" "site" {
  statement {
    sid       = "AllowCloudFrontRead"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.site.arn}/*"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    # Only our distribution, not every CloudFront distribution.
    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.site.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "site" {
  bucket = aws_s3_bucket.site.id
  policy = data.aws_iam_policy_document.site.json

  depends_on = [aws_s3_bucket_public_access_block.site]
}

resource "aws_s3_object" "files" {
  for_each = local.site_files

  bucket        = aws_s3_bucket.site.id
  key           = each.value
  source        = "${local.site_dir}/${each.value}"
  source_hash   = filemd5("${local.site_dir}/${each.value}")
  content_type  = local.file_content_types[each.value]
  cache_control = "public, max-age=300"
}
