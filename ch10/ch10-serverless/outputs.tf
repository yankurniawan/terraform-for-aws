output "api_url" {
  description = "Base URL of the orders HTTP API."
  value       = aws_apigatewayv2_api.orders.api_endpoint
}

output "worker_log_group" {
  description = "Log group of the worker function."
  value       = aws_cloudwatch_log_group.function["worker"].name
}

output "dlq_url" {
  description = "Queue that holds orders the worker failed to process."
  value       = aws_sqs_queue.orders_dlq.id
}
