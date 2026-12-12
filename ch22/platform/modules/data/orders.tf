# ----- Orders: Aurora PostgreSQL Serverless v2, as in Chapter 11

resource "aws_db_subnet_group" "orders" {
  name       = "${var.name}-orders"
  subnet_ids = var.database_subnet_ids
}

resource "aws_rds_cluster_parameter_group" "orders" {
  name_prefix = "${var.name}-orders-"
  family      = "aurora-postgresql18"
  description = "Orders database settings"

  parameter {
    name  = "rds.force_ssl"
    value = "1"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# A new suffix for each cluster, so the final snapshot from one teardown
# doesn't block the next.
resource "random_id" "final_snapshot" {
  byte_length = 4
}

resource "aws_rds_cluster" "orders" {
  cluster_identifier = "${var.name}-orders"
  engine             = "aurora-postgresql"
  engine_version     = var.orders_engine_version
  database_name      = "orders"
  master_username    = "orders_admin"

  # RDS creates the password, keeps it in Secrets Manager, and rotates it.
  manage_master_user_password = true

  storage_encrypted               = true
  db_subnet_group_name            = aws_db_subnet_group.orders.name
  vpc_security_group_ids          = [var.security_group_id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.orders.name

  serverlessv2_scaling_configuration {
    min_capacity             = var.orders_capacity.min
    max_capacity             = var.orders_capacity.max
    seconds_until_auto_pause = var.orders_capacity.min == 0 ? 600 : null
  }

  backup_retention_period      = var.protect ? 14 : 1
  preferred_backup_window      = "15:00-16:00" # UTC, 2-3 am AEDT
  preferred_maintenance_window = "sun:16:30-sun:17:30"

  deletion_protection = var.protect
  # Separate from protect, so tearing down production keeps the data.
  skip_final_snapshot = !var.final_snapshot
  final_snapshot_identifier = join("-", [
    var.name, "orders-final", random_id.final_snapshot.hex,
  ])
}

resource "aws_rds_cluster_instance" "orders" {
  count = var.orders_instance_count

  identifier         = "${var.name}-orders-${count.index + 1}"
  cluster_identifier = aws_rds_cluster.orders.id
  engine             = aws_rds_cluster.orders.engine
  engine_version     = aws_rds_cluster.orders.engine_version
  instance_class     = "db.serverless"
}
