# One trail for every account in the organisation, in every region.
resource "aws_cloudtrail" "org" {
  name           = var.trail_name
  s3_bucket_name = aws_s3_bucket.logs.id

  is_organization_trail         = true
  is_multi_region_trail         = true
  include_global_service_events = true
  enable_log_file_validation    = true

  # CloudTrail checks the bucket policy when the trail is created.
  depends_on = [aws_s3_bucket_policy.logs]
}
