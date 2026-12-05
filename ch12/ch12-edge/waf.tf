locals {
  # AWS managed rule groups, in the order they are evaluated.
  managed_rule_groups = [
    "AWSManagedRulesAmazonIpReputationList",
    "AWSManagedRulesCommonRuleSet",
    "AWSManagedRulesKnownBadInputsRuleSet",
  ]
}

# Web ACLs for CloudFront must be created in us-east-1.
resource "aws_wafv2_web_acl" "site" {
  region = "us-east-1"

  name  = "${var.name}-site"
  scope = "CLOUDFRONT"

  default_action {
    allow {}
  }

  # Block any IP address that sends too many requests.
  rule {
    name     = "rate-limit"
    priority = 0

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit              = var.rate_limit
        aggregate_key_type = "IP"
      }
    }

    visibility_config {
      metric_name                = "rate-limit"
      cloudwatch_metrics_enabled = true
      sampled_requests_enabled   = true
    }
  }

  dynamic "rule" {
    for_each = local.managed_rule_groups

    content {
      name     = rule.value
      priority = rule.key + 1

      # Use each rule's own action (block, count, ...) from the group.
      override_action {
        none {}
      }

      statement {
        managed_rule_group_statement {
          vendor_name = "AWS"
          name        = rule.value
        }
      }

      visibility_config {
        metric_name                = rule.value
        cloudwatch_metrics_enabled = true
        sampled_requests_enabled   = true
      }
    }
  }

  visibility_config {
    metric_name                = "${var.name}-site"
    cloudwatch_metrics_enabled = true
    sampled_requests_enabled   = true
  }
}
