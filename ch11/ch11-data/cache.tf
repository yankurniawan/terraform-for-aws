resource "aws_security_group" "cache" {
  name        = "${var.name}-cache"
  description = "Valkey cache"
  vpc_id      = data.aws_vpc.main.id
}

resource "aws_vpc_security_group_ingress_rule" "cache_from_app" {
  security_group_id            = aws_security_group.cache.id
  description                  = "Valkey from the application"
  ip_protocol                  = "tcp"
  from_port                    = 6379
  to_port                      = 6380
  referenced_security_group_id = data.aws_security_group.app.id
}

resource "aws_elasticache_serverless_cache" "checkout" {
  name                 = "${var.name}-checkout"
  engine               = "valkey"
  major_engine_version = "9"

  subnet_ids         = data.aws_subnets.database.ids
  security_group_ids = [aws_security_group.cache.id]

  # Upper limits, so a bug can't run up an unlimited bill.
  cache_usage_limits {
    data_storage {
      maximum = 1
      unit    = "GB"
    }

    ecpu_per_second {
      maximum = 1000
    }
  }

  snapshot_retention_limit = 1
  daily_snapshot_time      = "16:00" # UTC
}
