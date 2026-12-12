# Run from ch19/tfpolicy:
#   tfpolicy test --policies=policies --tests=tests

resource "aws_rds_cluster" "encrypted" {
  attrs = {
    cluster_identifier = "orders"
    engine             = "aurora-postgresql"
    storage_encrypted  = true
  }
}

resource "aws_rds_cluster" "unencrypted" {
  expect_failure = true

  attrs = {
    cluster_identifier = "orders"
    engine             = "aurora-postgresql"
    storage_encrypted  = false
  }
}
