resource "aws_db_subnet_group" "database" {
  name       = "${var.name}-database"
  subnet_ids = data.aws_subnets.database.ids
}

resource "aws_rds_cluster_parameter_group" "orders" {
  name_prefix = "${var.name}-orders-"
  family      = "aurora-postgresql18"
  description = "Orders database settings"

  # Refuse unencrypted connections.
  parameter {
    name  = "rds.force_ssl"
    value = "1"
  }

  # Log any query that takes longer than one second.
  parameter {
    name  = "log_min_duration_statement"
    value = "1000"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_rds_cluster" "orders" {
  cluster_identifier = "${var.name}-orders"
  engine             = "aurora-postgresql"
  engine_version     = var.orders_engine_version
  database_name      = "orders"
  master_username    = "orders_admin"

  # RDS creates the password and keeps it in Secrets Manager.
  manage_master_user_password = true

  db_subnet_group_name            = aws_db_subnet_group.database.name
  vpc_security_group_ids          = [data.aws_security_group.db.id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.orders.name

  storage_encrypted = true

  serverlessv2_scaling_configuration {
    min_capacity             = 0 # pause when idle
    max_capacity             = 2
    seconds_until_auto_pause = 900
  }

  backup_retention_period      = 7
  preferred_backup_window      = "16:00-17:00"         # UTC
  preferred_maintenance_window = "sun:17:30-sun:18:30" # UTC
  copy_tags_to_snapshot        = true

  deletion_protection       = var.protect
  skip_final_snapshot       = !var.protect
  final_snapshot_identifier = "${var.name}-orders-final"
}

resource "aws_rds_cluster_instance" "orders" {
  count = var.orders_instance_count

  identifier         = "${var.name}-orders-${count.index + 1}"
  cluster_identifier = aws_rds_cluster.orders.id
  instance_class     = "db.serverless"
  engine             = aws_rds_cluster.orders.engine
  engine_version     = aws_rds_cluster.orders.engine_version

  # The version changes only when engine_version does.
  auto_minor_version_upgrade = false
}
