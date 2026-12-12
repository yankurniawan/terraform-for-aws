locals {
  image = "public.ecr.aws/aws-containers/retail-store-sample"

  orders         = var.data.orders
  orders_address = "${var.data.orders.endpoint}:${var.data.orders.port}"
  secret         = var.data.orders.secret_arn
  checkout       = var.data.checkout

  # Settings every service shares.
  platform = {
    name_prefix        = var.name
    cluster_arn        = aws_ecs_cluster.this.arn
    cluster_name       = aws_ecs_cluster.this.name
    subnet_ids         = var.network.private_subnet_ids
    security_group_ids = [var.network.security_group_ids.app]
    scaling            = var.scaling
    spot               = var.spot
    log_retention_days = var.log_retention_days
  }
}

# ----- catalog: products, kept in memory for this example

module "catalog" {
  source = "../retail-service"

  name  = "catalog"
  image = "${local.image}-catalog:${var.retail_version}"

  platform = local.platform

  depends_on = [aws_ecs_cluster_capacity_providers.this]
}

# ----- carts: DynamoDB, with a task role that can use only its table

data "aws_iam_policy_document" "carts" {
  statement {
    actions = [
      "dynamodb:BatchGetItem",
      "dynamodb:BatchWriteItem",
      "dynamodb:DeleteItem",
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "dynamodb:Query",
      "dynamodb:Scan",
      "dynamodb:UpdateItem",
    ]
    resources = [
      var.data.carts.table_arn,
      "${var.data.carts.table_arn}/index/*",
    ]
  }
}

module "carts" {
  source = "../retail-service"

  name  = "carts"
  image = "${local.image}-cart:${var.retail_version}"
  environment = {
    RETAIL_CART_PERSISTENCE_PROVIDER            = "dynamodb"
    RETAIL_CART_PERSISTENCE_DYNAMODB_TABLE_NAME = var.data.carts.table_name
  }
  task_policy_json = data.aws_iam_policy_document.carts.json

  platform = local.platform

  depends_on = [aws_ecs_cluster_capacity_providers.this]
}

# ----- orders: Aurora PostgreSQL, credentials from Secrets Manager

module "orders" {
  source = "../retail-service"

  name   = "orders"
  image  = "${local.image}-orders:${var.retail_version}"
  cpu    = 512
  memory = 1024
  environment = {
    RETAIL_ORDERS_PERSISTENCE_PROVIDER = "postgres"
    RETAIL_ORDERS_PERSISTENCE_ENDPOINT = local.orders_address
    RETAIL_ORDERS_PERSISTENCE_NAME     = local.orders.database
  }
  # ECS reads the secret when the task starts; the value never reaches
  # Terraform or the task definition.
  secrets = {
    RETAIL_ORDERS_PERSISTENCE_USERNAME = "${local.secret}:username::"
    RETAIL_ORDERS_PERSISTENCE_PASSWORD = "${local.secret}:password::"
  }
  secret_arns = [local.secret]

  platform = local.platform

  depends_on = [aws_ecs_cluster_capacity_providers.this]
}

# ----- checkout: Valkey, which only accepts TLS connections

module "checkout" {
  source = "../retail-service"

  name  = "checkout"
  image = "${local.image}-checkout:${var.retail_version}"
  environment = {
    RETAIL_CHECKOUT_PERSISTENCE_PROVIDER = "redis"
    RETAIL_CHECKOUT_PERSISTENCE_REDIS_URL = join("", [
      "rediss://", local.checkout.endpoint, ":", local.checkout.port,
    ])
    RETAIL_CHECKOUT_ENDPOINTS_ORDERS = "http://orders:8080"
  }

  platform = local.platform

  depends_on = [aws_ecs_cluster_capacity_providers.this, module.orders]
}

# ----- ui: the only service behind the load balancer

module "ui" {
  source = "../retail-service"

  name   = "ui"
  image  = "${local.image}-ui:${var.retail_version}"
  cpu    = 512
  memory = 1024
  environment = {
    RETAIL_UI_ENDPOINTS_CATALOG  = "http://catalog:8080"
    RETAIL_UI_ENDPOINTS_CARTS    = "http://carts:8080"
    RETAIL_UI_ENDPOINTS_ORDERS   = "http://orders:8080"
    RETAIL_UI_ENDPOINTS_CHECKOUT = "http://checkout:8080"
  }
  target_group_arn = aws_lb_target_group.ui.arn
  publish          = false

  platform = local.platform

  # The UI calls the others by name, so they must exist first.
  depends_on = [
    aws_lb_listener.http,
    module.catalog,
    module.carts,
    module.checkout,
  ]
}
