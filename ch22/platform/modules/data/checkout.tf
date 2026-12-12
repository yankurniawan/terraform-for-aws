# ----- Checkout: Valkey serverless, with a ceiling on what it can cost

resource "aws_elasticache_serverless_cache" "checkout" {
  name                 = "${var.name}-checkout"
  engine               = "valkey"
  major_engine_version = "9"

  subnet_ids         = var.database_subnet_ids
  security_group_ids = [var.security_group_id]

  cache_usage_limits {
    data_storage {
      maximum = var.cache_max_storage_gb
      unit    = "GB"
    }

    ecpu_per_second {
      maximum = 1000
    }
  }

  snapshot_retention_limit = var.protect ? 7 : 0
}
