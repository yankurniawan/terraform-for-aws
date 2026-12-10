output "trail_arn" {
  description = "ARN of the organization trail."
  value       = aws_cloudtrail.org.arn
}

output "bucket_name" {
  description = "Bucket that receives the logs of every account."
  value       = aws_s3_bucket.logs.id
}
