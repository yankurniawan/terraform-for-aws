# Copy into ch08/ch08-ecs to stop Podinfo outside office hours, in
# environments where nobody needs it overnight.

variable "office_hours_only" {
  description = "Scale Podinfo to zero on weeknights and weekends."
  type        = bool
  default     = true
}

locals {
  podinfo_schedules = var.office_hours_only ? {
    # 7 am, Monday to Friday: back to the normal range.
    start = {
      schedule = "cron(0 7 ? * MON-FRI *)"
      min      = 1
      max      = 4
    }
    # 7 pm, Monday to Friday: nothing running until the morning.
    stop = {
      schedule = "cron(0 19 ? * MON-FRI *)"
      min      = 0
      max      = 0
    }
  } : {}
}

resource "aws_appautoscaling_scheduled_action" "podinfo" {
  for_each = local.podinfo_schedules

  name               = "podinfo-${each.key}"
  service_namespace  = aws_appautoscaling_target.podinfo.service_namespace
  resource_id        = aws_appautoscaling_target.podinfo.resource_id
  scalable_dimension = aws_appautoscaling_target.podinfo.scalable_dimension
  schedule           = each.value.schedule
  timezone           = "Australia/Sydney"

  scalable_target_action {
    min_capacity = each.value.min
    max_capacity = each.value.max
  }
}
