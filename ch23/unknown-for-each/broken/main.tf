# The map's keys are bucket names the provider generates, so Terraform
# can't know how many policies to plan, or what to call them.
resource "aws_s3_bucket" "logs" {
  count         = 2
  bucket_prefix = "tfaws-ch23-logs-"
}

resource "aws_s3_bucket_public_access_block" "logs" {
  for_each = { for b in aws_s3_bucket.logs : b.bucket => b.id }

  bucket                  = each.value
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
