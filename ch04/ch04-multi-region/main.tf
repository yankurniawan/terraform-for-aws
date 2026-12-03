resource "aws_s3_bucket" "regional" {
  for_each = var.bucket_regions

  region        = each.value
  bucket_prefix = "tfaws-${each.value}-"
}
