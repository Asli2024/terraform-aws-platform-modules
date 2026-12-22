# IAM Role for Lambda Function
resource "aws_iam_role" "lambda_role" {
  name = "${var.api_name}-lambda-role"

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

  tags = {
    Environment = var.environment
  }
}

# Lambda Execution Policy
resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Lambda Function - Hello World Example
resource "aws_lambda_function" "hello_world" {
  filename      = "lambda/hello.zip"
  function_name = "${var.api_name}-hello-world"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.handler"
  runtime       = "python3.11"

  source_code_hash = filebase64sha256("lambda/hello.zip")

  environment {
    variables = {
      ENVIRONMENT = var.environment
    }
  }

  tags = {
    Environment = var.environment
  }
}

# REST API Gateway with Lambda Integration
module "rest_api_gateway" {
  source = "../../"

  api_name        = var.api_name
  api_description = "Basic REST API Gateway Example with Lambda"
  environment     = var.environment
  stage_name      = "prod"

  # Logging Configuration
  enable_cloudwatch_logging = true
  log_retention_days        = 30
  enable_data_trace         = var.environment == "dev" ? true : false

  # Monitoring
  enable_metrics = true

  # Tracing
  enable_xray_tracing = var.environment == "dev" ? true : false

  # Throttling Configuration
  throttling_burst_limit = 5000
  throttling_rate_limit  = 10000

  # Lambda Integration
  lambda_integration_configs = {
    hello_world = {
      function_arn       = aws_lambda_function.hello_world.arn
      function_name      = aws_lambda_function.hello_world.function_name
      http_method        = "GET"
      resource_path      = "hello"
      authorization_type = "NONE"
      api_key_required   = false
    }
  }

  # Tags
  tags = {
    Environment = var.environment
    Example     = "BasicAPI"
    ManagedBy   = "Terraform"
  }

  depends_on = [aws_lambda_function.hello_world]
}

