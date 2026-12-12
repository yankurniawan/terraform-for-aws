output "active_cost_allocation_tags" {
  description = "Tag keys activated for cost allocation."
  value       = sort([for t in aws_ce_cost_allocation_tag.this : t.tag_key])
}

output "budgets" {
  description = "Budget names, with their monthly limit in USD."
  value = merge(
    { (aws_budgets_budget.total.name) = var.total_budget },
    {
      for env, b in aws_budgets_budget.environment :
      b.name => var.environment_budgets[env]
    },
  )
}
