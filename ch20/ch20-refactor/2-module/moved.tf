# Where each resource from step 1 went.

moved {
  from = aws_sqs_queue.orders
  to   = module.orders_queue.aws_sqs_queue.main
}

moved {
  from = aws_sqs_queue.orders_dlq
  to   = module.orders_queue.aws_sqs_queue.dlq
}

moved {
  from = aws_sqs_queue.payments
  to   = module.payments_queue.aws_sqs_queue.main
}

moved {
  from = aws_sqs_queue.payments_dlq
  to   = module.payments_queue.aws_sqs_queue.dlq
}
