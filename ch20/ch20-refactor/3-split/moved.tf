# The moves from step 2 stay until every copy of the state has applied
# them. Without the payments moves, a state still at step 1 would
# destroy those queues instead of letting them go.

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
