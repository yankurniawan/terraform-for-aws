# Step 2: the same queues, through a module.

module "orders_queue" {
  source = "../modules/queue"
  name   = "tfaws-ch20-orders"
}

module "payments_queue" {
  source = "../modules/queue"
  name   = "tfaws-ch20-payments"
}
