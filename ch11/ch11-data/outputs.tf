output "data_bucket" {
  description = "Name of the data bucket."
  value       = aws_s3_bucket.data.bucket
}

output "replica_bucket" {
  description = "Name of the replica bucket."
  value       = aws_s3_bucket.replica.bucket
}

output "orders_endpoint" {
  description = "Writer endpoint of the orders database."
  value       = aws_rds_cluster.orders.endpoint
}

output "orders_secret_arn" {
  description = "Secrets Manager secret holding the database password."
  value       = aws_rds_cluster.orders.master_user_secret[0].secret_arn
}

output "carts_table" {
  description = "Name of the carts DynamoDB table."
  value       = aws_dynamodb_table.carts.name
}

output "checkout_cache_endpoint" {
  description = "Endpoint of the checkout Valkey cache."
  value       = aws_elasticache_serverless_cache.checkout.endpoint[0].address
}
