# The data tier's contract, read by the app stack.
locals {
  published = {
    orders_endpoint   = aws_rds_cluster.orders.endpoint
    orders_port       = tostring(aws_rds_cluster.orders.port)
    orders_database   = aws_rds_cluster.orders.database_name
    orders_secret_arn = aws_rds_cluster.orders.master_user_secret[0].secret_arn
    carts_table_name  = aws_dynamodb_table.carts.name
    carts_table_arn   = aws_dynamodb_table.carts.arn
    checkout_endpoint = aws_elasticache_serverless_cache.checkout.endpoint[0].address
    checkout_port = tostring(
      aws_elasticache_serverless_cache.checkout.endpoint[0].port
    )
  }
}

resource "aws_ssm_parameter" "published" {
  for_each = local.published

  name  = "${var.parameter_path}/${each.key}"
  type  = "String"
  value = each.value
}
