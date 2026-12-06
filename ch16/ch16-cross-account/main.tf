data "aws_caller_identity" "current" {}

resource "aws_ssm_parameter" "hello" {
  name  = "/tfaws/${var.environment}/ch16/hello"
  type  = "String"
  value = "Deployed by ${data.aws_caller_identity.current.arn}"
}
