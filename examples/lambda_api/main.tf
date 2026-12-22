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
  name = "lambda-api-role"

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

# Example Lambda function for GET
resource "aws_lambda_function" "get_users" {
  filename      = "lambda/get_users.zip"
  function_name = "api-get-users"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.handler"
  runtime       = "python3.11"

  source_code_hash = filebase64sha256("lambda/get_users.zip")

  environment {
    variables = {
      ENVIRONMENT = "dev"
    }
  }
}

# Example Lambda function for POST
resource "aws_lambda_function" "create_user" {
  filename      = "lambda/create_user.zip"
  function_name = "api-create-user"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.handler"
  runtime       = "python3.11"

  source_code_hash = filebase64sha256("lambda/create_user.zip")

  environment {
    variables = {
      ENVIRONMENT = "dev"
    }
  }
}

# REST API Gateway module
module "rest_api_gateway" {
  source = "../../modules/rest_api_gateway"

  api_name        = "user-api"
  api_description = "User Management API with Lambda integration"
  environment     = "dev"
  stage_name      = "dev"

  enable_cloudwatch_logging = true
  log_retention_days        = 7
  enable_metrics            = true
  enable_xray_tracing       = false

  # Lambda integrations
  lambda_integration_configs = {
    get_users = {
      function_arn       = aws_lambda_function.get_users.arn
      function_name      = aws_lambda_function.get_users.function_name
      http_method        = "GET"
      resource_path      = "users"
      authorization_type = "NONE"
      api_key_required   = false
    }

    create_user = {
      function_arn       = aws_lambda_function.create_user.arn
      function_name      = aws_lambda_function.create_user.function_name
      http_method        = "POST"
      resource_path      = "users"
      authorization_type = "NONE"
      api_key_required   = false
    }
  }

  tags = {
    Example = "LambdaAPI"
    Project = "PlatformModule"
  }
}

output "api_invoke_url" {
  description = "API Gateway invoke URL"
  value       = module.rest_api_gateway.invoke_url
}

output "api_id" {
  description = "API Gateway ID"
  value       = module.rest_api_gateway.api_id
}

output "get_users_function_name" {
  description = "Get Users Lambda function name"
  value       = aws_lambda_function.get_users.function_name
}

output "create_user_function_name" {
  description = "Create User Lambda function name"
  value       = aws_lambda_function.create_user.function_name
}
