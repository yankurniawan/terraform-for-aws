output "test_role_arn" {
  description = "Set as the sandbox environment's TEST_ROLE_ARN variable."
  value       = aws_iam_role.test.arn
}
