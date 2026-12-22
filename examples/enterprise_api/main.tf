terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}

# IAM role for Lambda functions
resource "aws_iam_role" "lambda_role" {
  name = "enterprise-api-lambda-role-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

# Lambda execution policy
resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Example Lambda function for products
resource "aws_lambda_function" "get_products" {
  filename      = "lambda/get_products.zip"
  function_name = "enterprise-api-get-products-${var.environment}"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.handler"
  runtime       = "python3.11"

  source_code_hash = filebase64sha256("lambda/get_products.zip")

  environment {
    variables = {
      ENVIRONMENT = var.environment
    }
  }
}

# Example Lambda function for orders
resource "aws_lambda_function" "create_order" {
  filename      = "lambda/create_order.zip"
  function_name = "enterprise-api-create-order-${var.environment}"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.handler"
  runtime       = "python3.11"

  source_code_hash = filebase64sha256("lambda/create_order.zip")

  environment {
    variables = {
      ENVIRONMENT = var.environment
    }
  }
}

# Example Lambda function for admin
resource "aws_lambda_function" "get_users" {
  filename      = "lambda/get_users.zip"
  function_name = "enterprise-api-get-users-${var.environment}"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.handler"
  runtime       = "python3.11"

  source_code_hash = filebase64sha256("lambda/get_users.zip")

  environment {
    variables = {
      ENVIRONMENT = var.environment
    }
  }
}

# REST API Gateway module with enterprise features
module "rest_api_gateway" {
  source = "../../modules/rest_api_gateway"

  api_name        = "enterprise-api"
  api_description = "Enterprise REST API with advanced features"
  environment     = var.environment
  stage_name      = var.stage_name

  # Logging and Tracing
  enable_cloudwatch_logging = true
  log_retention_days        = var.environment == "prod" ? 90 : 30
  enable_xray_tracing       = var.environment == "prod" ? true : false

  # Throttling
  throttling_burst_limit = var.throttling_burst_limit
  throttling_rate_limit  = var.throttling_rate_limit

  # CORS Configuration
  enable_cors          = true
  cors_allowed_origins = var.cors_allowed_origins
  cors_allowed_methods = ["GET", "POST", "PUT", "DELETE", "OPTIONS"]
  cors_allowed_headers = ["Content-Type", "Authorization", "X-API-Key"]
  cors_expose_headers  = ["Content-Type", "X-Request-ID"]
  cors_max_age         = 7200

  # Monitoring
  enable_metrics = true

  # Lambda integrations
  lambda_integration_configs = {
    get_products = {
      function_arn       = aws_lambda_function.get_products.arn
      function_name      = aws_lambda_function.get_products.function_name
      http_method        = "GET"
      resource_path      = "products"
      authorization_type = "NONE"
      api_key_required   = false
    }

    create_order = {
      function_arn       = aws_lambda_function.create_order.arn
      function_name      = aws_lambda_function.create_order.function_name
      http_method        = "POST"
      resource_path      = "orders"
      authorization_type = "AWS_IAM"
      api_key_required   = false
    }

    get_users = {
      function_arn       = aws_lambda_function.get_users.arn
      function_name      = aws_lambda_function.get_users.function_name
      http_method        = "GET"
      resource_path      = "admin/users"
      authorization_type = "NONE"
      api_key_required   = true # Require API key
    }
  }

  tags = {
    Example      = "EnterpriseAPI"
    Project      = "PlatformModule"
    CostCenter   = "Engineering"
    Compliance   = "SOC2"
    BackupPolicy = "Daily"
  }
}

# Outputs
output "api_invoke_url" {
  description = "API Gateway invoke URL"
  value       = module.rest_api_gateway.invoke_url
}

output "api_id" {
  description = "API Gateway ID"
  value       = module.rest_api_gateway.api_id
}

output "api_name" {
  description = "API Gateway name"
  value       = module.rest_api_gateway.api_name
}

output "cloudwatch_log_group" {
  description = "CloudWatch log group for API"
  value       = module.rest_api_gateway.cloudwatch_log_group_name
}

output "deployment_id" {
  description = "API Gateway deployment ID"
  value       = module.rest_api_gateway.deployment_id
}
