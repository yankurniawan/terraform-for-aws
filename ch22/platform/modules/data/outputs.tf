output "orders_endpoint" {
  description = "Writer endpoint of the orders database."
  value       = aws_rds_cluster.orders.endpoint
}

output "carts_table_name" {
  description = "Name of the carts table."
  value       = aws_dynamodb_table.carts.name
}

output "checkout_endpoint" {
  description = "Address of the checkout cache."
  value       = aws_elasticache_serverless_cache.checkout.endpoint[0].address
}

output "parameter_path" {
  description = "SSM path where the endpoints are published."
  value       = var.parameter_path
}
