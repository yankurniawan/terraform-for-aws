output "url" {
  description = "Public URL of the load balancer."
  value       = "http://${aws_lb.web.dns_name}"
}

output "ami_id" {
  description = "AMI used by the launch template."
  value       = local.ami_id
}

output "autoscaling_group_name" {
  description = "Name of the Auto Scaling group."
  value       = aws_autoscaling_group.web.name
}
