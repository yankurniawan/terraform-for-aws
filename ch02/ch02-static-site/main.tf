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

  # The content type of each file, based on its extension.
  file_content_types = {
    for f in local.site_files : f => lookup(
      local.content_types,
      lower(reverse(split(".", f))[0]),
      "application/octet-stream",
    )
  }
}

# The bucket that holds the website files.
resource "aws_s3_bucket" "site" {
  bucket_prefix = var.bucket_prefix
}

# Turn on static website hosting.
resource "aws_s3_bucket_website_configuration" "site" {
  bucket = aws_s3_bucket.site.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }
}

# New buckets block all public access by default.
# A public website needs bucket policies to be allowed.
resource "aws_s3_bucket_public_access_block" "site" {
  bucket = aws_s3_bucket.site.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = false
  restrict_public_buckets = false
}

# Allow anyone to read (but not list or write) objects in the bucket.
data "aws_iam_policy_document" "public_read" {
  statement {
    sid       = "PublicReadGetObject"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.site.arn}/*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }
  }
}

resource "aws_s3_bucket_policy" "public_read" {
  bucket = aws_s3_bucket.site.id
  policy = data.aws_iam_policy_document.public_read.json

  # The policy is rejected while public policies are still blocked.
  depends_on = [aws_s3_bucket_public_access_block.site]
}

# Upload every file in the site/ directory.
resource "aws_s3_object" "files" {
  for_each = local.site_files

  bucket       = aws_s3_bucket.site.id
  key          = each.value
  source       = "${local.site_dir}/${each.value}"
  etag         = filemd5("${local.site_dir}/${each.value}")
  content_type = local.file_content_types[each.value]
}
