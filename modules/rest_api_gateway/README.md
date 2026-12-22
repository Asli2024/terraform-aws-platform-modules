# REST API Gateway Module

A production-ready Terraform module for AWS API Gateway that follows best practices for security, logging, monitoring, and Lambda integration.

## Features

- **API Gateway REST API** with regional endpoints
- **CloudWatch Logging** with configurable retention
- **X-Ray Tracing** support for distributed tracing
- **Lambda Integration** with automatic permissions
- **API Throttling** configuration for rate limiting
- **CloudWatch Metrics & Alarms** for monitoring
- **CORS Support** (configurable)
- **Request Validation** support
- **IAM Role Management** for logging
- **Environment-based Configuration**
- **Comprehensive Tagging** strategy

## Module Structure

```
rest_api_gateway/
├── main.tf           # Core API Gateway resources
├── variables.tf      # Input variables
├── output.tf         # Output values
├── data.tf          # Data sources
└── README.md        # This file
```

## Usage

### Basic Example

```hcl
module "api_gateway" {
  source = "../modules/rest_api_gateway"

  api_name    = "my-api"
  api_description = "My API description"
  environment = "prod"
  stage_name  = "prod"

  enable_cloudwatch_logging = true
  log_retention_days       = 30
  enable_metrics           = true

  tags = {
    Project = "MyProject"
    Owner   = "TeamA"
  }
}
```

### Lambda Integration Example

```hcl
module "api_gateway" {
  source = "../modules/rest_api_gateway"

  api_name    = "my-api"
  environment = "prod"
  stage_name  = "prod"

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
      authorization_type = "AWS_IAM"
      api_key_required   = false
    }
  }

  tags = {
    Project = "MyProject"
  }
}

resource "aws_lambda_function" "get_users" {
  filename      = "lambda/get_users.zip"
  function_name = "get-users"
  role          = aws_iam_role.lambda.arn
  handler       = "index.handler"
}

resource "aws_lambda_function" "create_user" {
  filename      = "lambda/create_user.zip"
  function_name = "create-user"
  role          = aws_iam_role.lambda.arn
  handler       = "index.handler"
}
```

### Advanced Configuration

```hcl
module "api_gateway" {
  source = "../modules/rest_api_gateway"

  api_name            = "advanced-api"
  environment         = "prod"
  stage_name          = "v1"

  # Logging and Tracing
  enable_cloudwatch_logging = true
  log_retention_days       = 90
  enable_xray_tracing      = true

  # Throttling
  throttling_burst_limit = 10000
  throttling_rate_limit  = 20000

  # CORS
  enable_cors             = true
  cors_allowed_origins    = ["https://app.example.com", "https://www.example.com"]
  cors_allowed_methods    = ["GET", "POST", "PUT", "DELETE", "OPTIONS"]
  cors_allowed_headers    = ["Content-Type", "Authorization", "X-API-Key"]
  cors_expose_headers     = ["Content-Type", "X-Request-ID"]
  cors_max_age           = 7200

  # Monitoring
  enable_metrics = true

  # Lambda Integrations
  lambda_integration_configs = {
    api_v1 = {
      function_arn       = aws_lambda_function.api_handler.arn
      function_name      = aws_lambda_function.api_handler.function_name
      http_method        = "POST"
      resource_path      = "api"
      authorization_type = "AWS_IAM"
      api_key_required   = true
    }
  }

  tags = {
    Project     = "AdvancedAPI"
    CostCenter  = "Engineering"
    Compliance  = "SOC2"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `api_name` | Name of the API Gateway | `string` | | ✓ |
| `api_description` | Description of the API | `string` | `""` | |
| `environment` | Environment name (dev, staging, prod) | `string` | | ✓ |
| `stage_name` | Stage name for API deployment | `string` | `"prod"` | |
| `enable_cloudwatch_logging` | Enable CloudWatch logging | `bool` | `true` | |
| `log_retention_days` | CloudWatch log retention in days | `number` | `30` | |
| `enable_xray_tracing` | Enable X-Ray tracing | `bool` | `false` | |
| `throttling_burst_limit` | API throttling burst limit | `number` | `5000` | |
| `throttling_rate_limit` | API throttling rate limit | `number` | `10000` | |
| `enable_cors` | Enable CORS | `bool` | `false` | |
| `cors_allowed_origins` | CORS allowed origins | `list(string)` | `["*"]` | |
| `cors_allowed_methods` | CORS allowed methods | `list(string)` | `["GET", "POST", "PUT", "DELETE", "OPTIONS"]` | |
| `cors_allowed_headers` | CORS allowed headers | `list(string)` | `["Content-Type", "Authorization"]` | |
| `cors_expose_headers` | CORS expose headers | `list(string)` | `["Content-Type"]` | |
| `cors_max_age` | CORS max age in seconds | `number` | `3600` | |
| `enable_request_validation` | Enable request validation | `bool` | `false` | |
| `api_key_selection_expression` | API key selection expression | `string` | `"$request.header.X-API-Key"` | |
| `enable_metrics` | Enable detailed CloudWatch metrics | `bool` | `true` | |
| `lambda_integration_configs` | Lambda integration configurations | `map(object(...))` | `{}` | |
| `tags` | Tags to apply to resources | `map(string)` | `{}` | |

## Outputs

| Name | Description |
|------|-------------|
| `api_id` | API Gateway REST API ID |
| `api_arn` | API Gateway REST API ARN |
| `api_execution_arn` | API Gateway REST API execution ARN |
| `api_name` | API Gateway REST API name |
| `root_resource_id` | API Gateway root resource ID |
| `stage_name` | API Gateway stage name |
| `stage_arn` | API Gateway stage ARN |
| `invoke_url` | API Gateway stage invoke URL |
| `cloudwatch_log_group_name` | CloudWatch log group name |
| `cloudwatch_log_group_arn` | CloudWatch log group ARN |
| `api_key_selection_expression` | API key selection expression |
| `deployment_id` | API Gateway deployment ID |

## Best Practices Implemented

### Security
- **IAM Roles**: Dedicated IAM role for CloudWatch logging with minimal permissions
- **Resource-based Policies**: Environment-specific API policies (prod only)
- **API Key Support**: Built-in support for API key-based access control

### Logging & Monitoring
- **CloudWatch Logs**: Comprehensive structured logging with custom format
- **Log Retention**: Configurable retention policies
- **CloudWatch Alarms**: Automatic alarms for 5XX errors and throttling
- **X-Ray Integration**: Distributed tracing support for debugging

### Performance
- **Throttling Configuration**: Built-in rate limiting to prevent abuse
- **Deployment Triggers**: Automatic redeployment on configuration changes using SHA1 hashing
- **Regional Endpoints**: REGIONAL endpoint type for optimal latency

### Maintainability
- **Environment-based Configuration**: Different settings per environment
- **Comprehensive Tagging**: Automatic tagging with environment, managed-by, and module info
- **Input Validation**: Variable validation for critical inputs
- **Modular Design**: Easy to extend with additional integrations

### Lambda Integration
- **Automatic Permissions**: Terraform manages Lambda invoke permissions
- **Proxy Integration**: Uses AWS_PROXY for simplified Lambda integration
- **Error Handling**: Proper integration response configuration

## Environment-Specific Behavior

### Development
- Data tracing enabled for detailed debugging
- INFO level logging
- Full CloudWatch logs enabled

### Staging/Production
- Data tracing disabled for security
- INFO level logging
- Full CloudWatch logs enabled
- API resource policy (production only)

## Examples

### Example 1: Simple REST API

See `examples/simple_api` directory.

### Example 2: API with Lambda

See `examples/lambda_api` directory.

### Example 3: Enterprise API

See `examples/enterprise_api` directory with CORS, X-Ray, and multiple Lambda integrations.

## Troubleshooting

### API Deployment Not Updating

The module uses SHA1 hashing to detect changes. If resources don't update:
1. Check the `triggers` in `aws_api_gateway_deployment`
2. Run `terraform apply -refresh-only` to refresh state
3. Run `terraform apply` to deploy changes

### CloudWatch Logs Not Appearing

1. Verify `enable_cloudwatch_logging = true`
2. Check IAM role has correct permissions
3. Ensure `aws_api_gateway_account` is created
4. Wait a few minutes for logs to appear

### Lambda Not Invoking

1. Verify Lambda function ARN and name are correct
2. Check Lambda function exists and is in same region
3. Verify `aws_lambda_permission` was created
4. Check Lambda function IAM role has correct permissions

## Migration from Other API Gateway Modules

If migrating from another module:
1. Update your module source to point to this module
2. Map your existing variables to the new variable names
3. Run `terraform plan` to review changes
4. Apply changes with `terraform apply`

## Contributing

To improve this module:
1. Test changes in a non-production environment
2. Update documentation
3. Ensure backward compatibility where possible
4. Add new features as optional (default values should maintain existing behavior)

## License

Same as parent module

## Support

For issues and questions, refer to the main module documentation or contact the platform team.
