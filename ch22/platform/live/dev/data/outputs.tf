output "orders_endpoint" {
  description = "Writer endpoint of the orders database."
  value       = module.data.orders_endpoint
}

output "carts_table_name" {
  description = "Name of the carts table."
  value       = module.data.carts_table_name
}
