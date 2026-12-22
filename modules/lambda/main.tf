locals {
  vpc_execution_policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
  execution_role_name      = var.execution_role_name != null ? var.execution_role_name : "${substr(var.function_name, 0, 40)}-lambda-execution"
}

resource "aws_iam_role" "this" {
  name = local.execution_role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = "sts:AssumeRole"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "this" {
  for_each = toset(concat([local.vpc_execution_policy_arn], var.additional_policy_arns))

  role       = aws_iam_role.this.name
  policy_arn = each.value
}

resource "aws_iam_role_policy" "custom" {
  count = var.custom_policy_json == null ? 0 : 1

  name   = "${substr(var.function_name, 0, 40)}-custom"
  role   = aws_iam_role.this.id
  policy = var.custom_policy_json
}

resource "aws_lambda_function" "this" {
  function_name    = var.function_name
  description      = var.description
  role             = aws_iam_role.this.arn
  runtime          = var.runtime
  handler          = var.handler
  filename         = var.package_path
  source_code_hash = filebase64sha256(var.package_path)

  timeout                        = var.timeout
  memory_size                    = var.memory_size
  architectures                  = var.architectures
  publish                        = var.publish
  reserved_concurrent_executions = var.reserved_concurrent_executions
  tags                           = var.tags

  dynamic "environment" {
    for_each = length(var.environment_variables) == 0 ? [] : [var.environment_variables]
    content {
      variables = environment.value
    }
  }

  vpc_config {
    subnet_ids         = var.subnet_ids
    security_group_ids = var.security_group_ids
  }

  depends_on = [
    aws_iam_role_policy_attachment.this,
    aws_iam_role_policy.custom
  ]
}