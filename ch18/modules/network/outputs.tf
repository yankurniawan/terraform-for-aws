output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets, one per availability zone."
  value       = aws_subnet.private[*].id

  # Callers rely on one private subnet per AZ for high availability.
  precondition {
    condition = (
      length(distinct(aws_subnet.private[*].availability_zone))
      == var.az_count
    )
    error_message = "Each private subnet must be in a different AZ."
  }
}

output "parameter_path" {
  description = "SSM path where the IDs are published."
  value       = var.parameter_path
}
