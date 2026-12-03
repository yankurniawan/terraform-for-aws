output "buckets" {
  description = "Bucket name in each region."
  value       = { for r, b in aws_s3_bucket.regional : r => b.id }
}
