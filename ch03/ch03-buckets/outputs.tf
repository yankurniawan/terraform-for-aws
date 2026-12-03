output "bucket_names" {
  description = "Bucket names, keyed by purpose."
  value       = { for name, bucket in aws_s3_bucket.this : name => bucket.id }
}
