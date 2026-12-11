# One monitor per environment, so an anomaly says where it happened.
resource "aws_ce_anomaly_monitor" "environment" {
  for_each = var.environment_budgets

  name         = "${var.name}-${each.key}"
  monitor_type = "CUSTOM"

  monitor_specification = jsonencode({
    And            = null
    CostCategories = null
    Dimensions     = null
    Not            = null
    Or             = null

    Tags = {
      Key          = "Environment"
      MatchOptions = null
      Values       = [each.key]
    }
  })

  depends_on = [aws_ce_cost_allocation_tag.this]
}

resource "aws_ce_anomaly_subscription" "daily" {
  name      = "${var.name}-daily"
  frequency = "DAILY"

  monitor_arn_list = [
    for m in aws_ce_anomaly_monitor.environment : m.arn
  ]

  subscriber {
    type    = "EMAIL"
    address = var.alert_email
  }

  threshold_expression {
    dimension {
      key           = "ANOMALY_TOTAL_IMPACT_ABSOLUTE"
      match_options = ["GREATER_THAN_OR_EQUAL"]
      values        = [tostring(var.anomaly_threshold)]
    }
  }
}
