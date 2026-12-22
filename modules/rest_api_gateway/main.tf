terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

locals {
  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      ManagedBy   = "Terraform"
      Module      = "rest-api-gateway"
    }
  )
}

resource "aws_api_gateway_rest_api" "main" {
  name        = "${var.api_name}-${var.environment}"
  description = var.api_description

  endpoint_configuration {
    types = ["REGIONAL"]
  }

  tags = local.common_tags
}

resource "aws_api_gateway_account" "main" {
  count               = var.enable_cloudwatch_logging ? 1 : 0
  cloudwatch_role_arn = aws_iam_role.api_gateway_cloudwatch[0].arn
}

resource "aws_iam_role" "api_gateway_cloudwatch" {
  count = var.enable_cloudwatch_logging ? 1 : 0
  name  = "${var.api_name}-api-gateway-cloudwatch-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "apigateway.amazonaws.com"
        }
      }
    ]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy" "api_gateway_cloudwatch" {
  count = var.enable_cloudwatch_logging ? 1 : 0
  name  = "${var.api_name}-api-gateway-cloudwatch-policy"
  role  = aws_iam_role.api_gateway_cloudwatch[0].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams",
          "logs:PutLogEvents",
          "logs:GetLogEvents",
          "logs:FilterLogEvents"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_cloudwatch_log_group" "api_gateway" {
  count             = var.enable_cloudwatch_logging ? 1 : 0
  name              = "/aws/apigateway/${var.api_name}-${var.environment}"
  retention_in_days = var.log_retention_days

  tags = local.common_tags
}

resource "aws_api_gateway_stage" "main" {
  deployment_id        = aws_api_gateway_deployment.main.id
  rest_api_id          = aws_api_gateway_rest_api.main.id
  stage_name           = var.stage_name
  xray_tracing_enabled = var.enable_xray_tracing

  # Throttle settings for the stage
  burst_limit = var.throttling_burst_limit
  rate_limit  = var.throttling_rate_limit

  variables = {
    environment = var.environment
  }

  dynamic "access_log_setting" {
    for_each = var.enable_cloudwatch_logging ? [1] : []
    content {
      destination_arn = aws_cloudwatch_log_group.api_gateway[0].arn
      format = jsonencode({
        requestId          = "$context.requestId"
        ip                 = "$context.identity.sourceIp"
        httpMethod         = "$context.httpMethod"
        resourcePath       = "$context.resourcePath"
        status             = "$context.status"
        protocol           = "$context.protocol"
        responseLength     = "$context.responseLength"
        integrationLatency = "$context.integration.latency"
        userAgent          = "$context.identity.userAgent"
        requestTime        = "$context.requestTime"
        error              = "$context.error.message"
        errorType          = "$context.error.messageString"
      })
    }
  }

  tags = local.common_tags

  depends_on = [
    aws_api_gateway_account.main
  ]
}

resource "aws_api_gateway_method_settings" "all" {
  rest_api_id = aws_api_gateway_rest_api.main.id
  stage_name  = aws_api_gateway_stage.main.stage_name
  method_path = "*/*"

  settings {
    metrics_enabled    = var.enable_metrics
    logging_level      = var.enable_cloudwatch_logging ? "INFO" : "OFF"
    data_trace_enabled = var.enable_data_trace
  }

  depends_on = [
    aws_api_gateway_method.proxy,
    aws_api_gateway_integration.lambda,
  ]
}

resource "aws_api_gateway_resource" "proxy" {
  for_each    = var.lambda_integration_configs
  rest_api_id = aws_api_gateway_rest_api.main.id
  parent_id   = aws_api_gateway_rest_api.main.root_resource_id
  path_part   = each.value.resource_path
}

resource "aws_api_gateway_method" "proxy" {
  for_each         = var.lambda_integration_configs
  rest_api_id      = aws_api_gateway_rest_api.main.id
  resource_id      = aws_api_gateway_resource.proxy[each.key].id
  http_method      = each.value.http_method
  authorization    = each.value.authorization_type
  api_key_required = each.value.api_key_required
}

resource "aws_api_gateway_integration" "lambda" {
  for_each    = var.lambda_integration_configs
  rest_api_id = aws_api_gateway_rest_api.main.id
  resource_id = aws_api_gateway_resource.proxy[each.key].id
  http_method = aws_api_gateway_method.proxy[each.key].http_method
  type        = "AWS_PROXY"
  uri         = "arn:aws:apigateway:${data.aws_region.current.name}:lambda:path/2015-03-31/functions/${each.value.function_arn}/invocations"

  integration_http_method = "POST"
}

resource "aws_api_gateway_integration_response" "lambda" {
  for_each    = var.lambda_integration_configs
  rest_api_id = aws_api_gateway_rest_api.main.id
  resource_id = aws_api_gateway_resource.proxy[each.key].id
  http_method = aws_api_gateway_method.proxy[each.key].http_method
  status_code = "200"

  depends_on = [aws_api_gateway_integration.lambda]
}

resource "aws_api_gateway_method_response" "proxy" {
  for_each    = var.lambda_integration_configs
  rest_api_id = aws_api_gateway_rest_api.main.id
  resource_id = aws_api_gateway_resource.proxy[each.key].id
  http_method = aws_api_gateway_method.proxy[each.key].http_method
  status_code = "200"

  response_models = {
    "application/json" = "Empty"
  }
}

resource "aws_lambda_permission" "api_gateway" {
  for_each      = var.lambda_integration_configs
  statement_id  = "AllowAPIGatewayInvoke-${each.key}"
  action        = "lambda:InvokeFunction"
  function_name = each.value.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.main.execution_arn}/*/*"
}

resource "aws_api_gateway_deployment" "main" {
  rest_api_id = aws_api_gateway_rest_api.main.id

  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_resource.proxy,
      aws_api_gateway_method.proxy,
      aws_api_gateway_integration.lambda,
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [
    aws_api_gateway_integration.lambda,
    aws_api_gateway_method.proxy,
  ]
}

resource "aws_api_gateway_rest_api_policy" "main" {
  count       = var.environment == "prod" ? 1 : 0
  rest_api_id = aws_api_gateway_rest_api.main.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = "*"
        Action    = "execute-api:Invoke"
        Resource  = "${aws_api_gateway_rest_api.main.execution_arn}/*"
      }
    ]
  })
}

resource "aws_cloudwatch_metric_alarm" "api_errors" {
  count               = var.enable_metrics ? 1 : 0
  alarm_name          = "${var.api_name}-${var.environment}-api-errors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "5XXError"
  namespace           = "AWS/ApiGateway"
  period              = "300"
  statistic           = "Sum"
  threshold           = "10"
  alarm_description   = "Alert when API Gateway 5XX errors exceed threshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    ApiName = aws_api_gateway_rest_api.main.name
    Stage   = aws_api_gateway_stage.main.stage_name
  }

  tags = local.common_tags
}

resource "aws_cloudwatch_metric_alarm" "api_throttling" {
  count               = var.enable_metrics ? 1 : 0
  alarm_name          = "${var.api_name}-${var.environment}-throttling"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "Count"
  namespace           = "AWS/ApiGateway"
  period              = "300"
  statistic           = "Sum"
  threshold           = "100"
  alarm_description   = "Alert when API throttling occurs"
  treat_missing_data  = "notBreaching"

  dimensions = {
    ApiName = aws_api_gateway_rest_api.main.name
    Stage   = aws_api_gateway_stage.main.stage_name
  }

  tags = local.common_tags
}
