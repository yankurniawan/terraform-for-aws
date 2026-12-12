output "regions" {
  description = "Regions the settings were applied in."
  value       = sort(tolist(var.regions))
}

output "analyzer_arns" {
  description = "IAM Access Analyzer in each region."
  value       = { for r, a in aws_accessanalyzer_analyzer.this : r => a.arn }
}
