output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}

output "attachment_id" {
  description = "ID of the Transit Gateway attachment."
  value       = local.attachment_id
}
