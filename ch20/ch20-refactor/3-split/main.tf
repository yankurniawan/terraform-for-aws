# Step 3: the payments team takes its queue to its own stack.

module "orders_queue" {
  source = "../modules/queue"
  name   = "tfaws-ch20-orders"
}

# Forget the payments queues without destroying them. The payments
# stack imports them.
removed {
  from = module.payments_queue

  lifecycle {
    destroy = false
  }
}
