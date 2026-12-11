# Safe defaults for one account. Every setting except the S3 one is
# per region, so it's applied in each region in var.regions.

# ----- Encryption

# Encrypt every new EBS volume, and the snapshots made from it, with
# the AWS managed key unless a request names another key.
resource "aws_ebs_encryption_by_default" "this" {
  for_each = var.regions
  region   = each.key

  enabled = true
}

# ----- Public access

# No public buckets or objects, whatever a bucket's own settings say.
resource "aws_s3_account_public_access_block" "this" {
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# No public EBS snapshots.
resource "aws_ebs_snapshot_block_public_access" "this" {
  for_each = var.regions
  region   = each.key

  state = "block-all-sharing"
}

# No new public AMIs.
resource "aws_ec2_image_block_public_access" "this" {
  for_each = var.regions
  region   = each.key

  state = "block-new-sharing"
}

# ----- Instances

# New instances require IMDSv2 unless their launch settings say
# otherwise.
resource "aws_ec2_instance_metadata_defaults" "this" {
  for_each = var.regions
  region   = each.key

  http_tokens = "required"
}

# ----- Logging

# CloudWatch telemetry config finds resources whose logs are off.
# Telemetry rules need it, one per region.
resource "aws_observabilityadmin_telemetry_evaluation" "this" {
  for_each = var.regions
  region   = each.key
}

# Flow logs for rejected traffic on every VPC, including VPCs created
# later. CloudWatch creates them, with its own service-linked role.
resource "aws_observabilityadmin_telemetry_rule" "vpc_flow_logs" {
  for_each = var.regions
  region   = each.key

  rule_name = "${var.name}-vpc-flow-logs"

  rule {
    resource_type  = "AWS::EC2::VPC"
    telemetry_type = "Logs"

    destination_configuration {
      destination_type  = "cloud-watch-logs"
      retention_in_days = var.flow_log_retention_days

      vpc_flow_log_parameters {
        traffic_type = "REJECT"
      }
    }
  }

  depends_on = [aws_observabilityadmin_telemetry_evaluation.this]
}

# ----- Detection

# Reports resources shared outside the account, such as a bucket or
# KMS key policy that trusts another account. Free for this use.
resource "aws_accessanalyzer_analyzer" "this" {
  for_each = var.regions
  region   = each.key

  analyzer_name = "${var.name}-account"
  type          = "ACCOUNT"
}
