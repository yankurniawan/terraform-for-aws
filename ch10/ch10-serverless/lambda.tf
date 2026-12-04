locals {
  # The function and its layer must use the same runtime.
  python_runtime = "python3.14"

  functions = {
    api = {
      description = "HTTP API for placing orders"
      timeout     = 10
      environment = {
        EVENT_BUS_NAME = aws_cloudwatch_event_bus.orders.name
      }
      policy = data.aws_iam_policy_document.api.json
    }
    worker = {
      description = "Processes orders from the SQS queue"
      timeout     = 30
      environment = {}
      policy      = data.aws_iam_policy_document.worker.json
    }
  }
}

# Package each function's source directory as a zip file.
data "archive_file" "function" {
  for_each = local.functions

  type        = "zip"
  source_dir  = "${path.module}/src/${each.key}"
  output_path = "${path.module}/build/${each.key}.zip"
}

# Shared code, packaged once as a layer.
data "archive_file" "common" {
  type        = "zip"
  source_dir  = "${path.module}/src/layers/common"
  output_path = "${path.module}/build/common-layer.zip"
}

resource "aws_lambda_layer_version" "common" {
  layer_name               = "${var.name}-common"
  filename                 = data.archive_file.common.output_path
  source_code_hash         = data.archive_file.common.output_base64sha256
  compatible_runtimes      = [local.python_runtime]
  compatible_architectures = ["arm64"]
}

resource "aws_cloudwatch_log_group" "function" {
  for_each = local.functions

  name              = "/aws/lambda/${var.name}-orders-${each.key}"
  retention_in_days = var.log_retention_days
}

resource "aws_lambda_function" "this" {
  for_each = local.functions

  function_name    = "${var.name}-orders-${each.key}"
  description      = each.value.description
  role             = aws_iam_role.function[each.key].arn
  runtime          = local.python_runtime
  architectures    = ["arm64"]
  handler          = "app.handler"
  filename         = data.archive_file.function[each.key].output_path
  source_code_hash = data.archive_file.function[each.key].output_base64sha256
  layers           = [aws_lambda_layer_version.common.arn]
  memory_size      = 256
  timeout          = each.value.timeout
  publish          = true

  environment {
    variables = each.value.environment
  }

  logging_config {
    log_format = "JSON"
    log_group  = aws_cloudwatch_log_group.function[each.key].name
  }

  depends_on = [
    aws_iam_role_policy.logs,
    aws_iam_role_policy.function,
  ]
}

# Callers use the alias, never $LATEST.
resource "aws_lambda_alias" "live" {
  for_each = local.functions

  name             = "live"
  function_name    = aws_lambda_function.this[each.key].function_name
  function_version = aws_lambda_function.this[each.key].version
}
