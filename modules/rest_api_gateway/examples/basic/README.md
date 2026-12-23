# Basic REST API Gateway Example with Lambda Integration

This example demonstrates a **complete, working API Gateway** with Lambda function integration.

## Overview

This example creates:
- ✅ AWS Lambda function (Python 3.11)
- ✅ IAM role for Lambda
- ✅ API Gateway REST API
- ✅ GET /hello endpoint (Lambda integration)
- ✅ CloudWatch logging
- ✅ CloudWatch metrics
- ✅ CloudWatch alarms
- ✅ X-Ray tracing (dev only)

**Note**: This basic example does NOT require API keys. For production APIs with throttling, see **Adding API Usage Plans & Throttling** below.

## Setup & Deployment

### 1. Build Lambda Package

```bash
cd lambda
bash build.sh
cd ..
```

This creates `lambda/hello.zip` from `lambda/index.py`.

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Review the plan

```bash
terraform plan
```

### 4. Apply the configuration

```bash
terraform apply
```

Type `yes` to confirm. Deployment takes ~1-2 minutes.

### 5. Get the API Endpoint

```bash
terraform output hello_endpoint
```

Output:
```
hello_endpoint = "https://abc123.execute-api.us-east-1.amazonaws.com/prod/hello"
```

## Testing the API

### Call the Endpoint

```bash
# Simple GET request
curl https://abc123.execute-api.us-east-1.amazonaws.com/prod/hello

# Pretty print JSON response
curl https://abc123.execute-api.us-east-1.amazonaws.com/prod/hello | jq .
```

**Expected response:**
```json
{
  "message": "Hello from Lambda!",
  "environment": "dev",
  "timestamp": "2024-01-15T10:30:45.123456",
  "path": "/hello",
  "method": "GET",
  "request_id": "abc-123-def"
}
```

### View Lambda Logs

```bash
# Watch logs in real-time
aws logs tail /aws/lambda/basic-api-hello-world --follow
```

### View API Logs

```bash
# Watch API Gateway logs
aws logs tail /aws/apigateway/basic-api-dev --follow
```

### View Metrics

```bash
# Get request count
aws cloudwatch get-metric-statistics \
  --namespace AWS/ApiGateway \
  --metric-name Count \
  --start-time 2024-01-01T00:00:00Z \
  --end-time 2024-01-02T00:00:00Z \
  --period 3600 \
  --statistics Sum
```

## Configuration

### Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `aws_region` | us-east-1 | AWS region to deploy to |
| `environment` | dev | Environment name (dev/staging/prod) |
| `api_name` | basic-api | API Gateway name |

### Modify Configuration

Edit `variables.tf` or `example.tfvars`:

```hcl
# Change API name
api_name = "my-api"

# Change environment
environment = "prod"

# Change region
aws_region = "eu-west-1"
```

Then apply:
```bash
terraform apply
```

## File Structure

```
examples/basic/
├── provider.tf              - AWS provider config
├── version.tf               - Terraform version
├── variables.tf             - Input variables
├── main.tf                  - API Gateway + Lambda setup
├── outputs.tf               - Output definitions
├── example.tfvars           - Example values
├── README.md                - This file
└── lambda/
    ├── index.py             - Lambda handler code
    ├── build.sh             - Build script
    └── hello.zip            - Deployment package (created by build.sh)
```

## Lambda Function Details

### File: `lambda/index.py`

```python
def handler(event, context):
    # Event: API Gateway request
    # Context: Lambda runtime info
    
    return {
        'statusCode': 200,
        'body': json.dumps({'message': 'Hello from Lambda!'})
    }
```

### Environment Variables

The Lambda function has access to:
- `ENVIRONMENT` - Set to the deployment environment (dev/staging/prod)

### Request Handling

The Lambda function receives the full API Gateway event and can access:
- Request path: `event['path']`
- HTTP method: `event['httpMethod']`
- Query parameters: `event['queryStringParameters']`
- Headers: `event['headers']`
- Body: `event['body']`
- Request ID: `event['requestContext']['requestId']`

## Modifying the Lambda Function

### Edit the Code

Edit `lambda/index.py`:

```python
def handler(event, context):
    # Your custom logic here
    return {
        'statusCode': 200,
        'body': json.dumps({'message': 'Your response'})
    }
```

### Rebuild and Deploy

```bash
cd lambda
bash build.sh
cd ..
terraform apply
```

## Adding More Endpoints

To add another endpoint, modify `main.tf`:

```hcl
# 1. Create another Lambda function
resource "aws_lambda_function" "get_users" {
  # ... Lambda config ...
}

# 2. Add to lambda_integration_configs
lambda_integration_configs = {
  hello_world = {
    # ... existing config ...
  }
  
  get_users = {
    function_arn       = aws_lambda_function.get_users.arn
    function_name      = aws_lambda_function.get_users.function_name
    http_method        = "GET"
    resource_path      = "users"
    authorization_type = "NONE"
    api_key_required   = false
  }
}
```

Then apply:
```bash
terraform apply
```

## Enabling CORS

To enable CORS for browser access:

```hcl
module "rest_api_gateway" {
  # ... existing config ...
  
  enable_cors           = true
  cors_allowed_origins  = ["https://app.example.com"]
  cors_allowed_methods  = ["GET", "POST", "PUT", "DELETE"]
  cors_allowed_headers  = ["Content-Type", "Authorization"]
}
```

## Adding API Usage Plans & Throttling (Best Practice)

For production APIs, configure throttling using AWS API Gateway Usage Plans:

```hcl
# Create a Usage Plan with throttle settings
resource "aws_api_gateway_usage_plan" "main" {
  name       = "${var.api_name}-usage-plan"
  api_stages {
    api_id = module.rest_api_gateway.api_id
    stage  = module.rest_api_gateway.stage_name
  }
  
  # Configure throttling limits
  throttle_settings {
    burst_limit = 5000   # Burst capacity
    rate_limit  = 10000  # Requests per second
  }
}

# Create an API Key
resource "aws_api_gateway_api_key" "main" {
  name    = "${var.api_name}-api-key"
  enabled = true
}

# Associate the API Key with the Usage Plan
resource "aws_api_gateway_usage_plan_key" "main" {
  key_id        = aws_api_gateway_api_key.main.id
  usage_plan_id = aws_api_gateway_usage_plan.main.id
  key_type      = "API_KEY"
}

# Update your endpoint to require the API key
lambda_integration_configs = {
  hello_world = {
    # ... existing config ...
    api_key_required = true  # Require API key for throttling
  }
}
```

Then call with:
```bash
API_KEY=$(terraform output -raw api_key_value)
curl -H "X-API-Key: $API_KEY" \
  https://abc123.execute-api.us-east-1.amazonaws.com/prod/hello
```

**Why this matters:**
- **Throttling via Usage Plans** is the AWS-recommended approach
- **Account-level protection** - Throttles entire API account
- **Cost control** - Prevents runaway costs from bad actors
- **SLA compliance** - Enforce service level agreements

See [BEST_PRACTICES.md](../../BEST_PRACTICES.md) for more patterns.


## Troubleshooting

### "lambda/hello.zip not found"

Run the build script:
```bash
cd lambda
bash build.sh
cd ..
```

### "terraform init" fails

Check AWS credentials:
```bash
aws sts get-caller-identity
```

### No logs appearing

1. Wait 1-2 minutes for logs to appear
2. Check Lambda logs: `aws logs tail /aws/lambda/basic-api-hello-world`
3. Check API logs: `aws logs tail /aws/apigateway/basic-api-dev`

### API returns 502 Gateway Error

Check Lambda function logs:
```bash
aws logs tail /aws/lambda/basic-api-hello-world --follow
```

Common issues:
- Missing `Content-Type` header in response
- Invalid JSON in response body
- Handler returning wrong format

### Deployment hangs

Press Ctrl+C and try again (safe to retry).

## Outputs

After `terraform apply`, you'll get:

- **api_id** - API Gateway ID
- **api_name** - API Gateway name
- **invoke_url** - Base API URL
- **hello_endpoint** - Full URL to /hello endpoint
- **stage_name** - Deployment stage
- **cloudwatch_log_group** - CloudWatch log group name
- **lambda_function_name** - Lambda function name
- **lambda_function_arn** - Lambda function ARN

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

Type `yes` to confirm. This will remove:
- API Gateway
- Lambda function
- IAM role
- CloudWatch logs
- All related resources

## Next Steps

1. ✅ Modify Lambda function to do something useful
2. ✅ Add more endpoints
3. ✅ Enable CORS for browser apps
4. ✅ Add API key or IAM authentication
5. ✅ Set up custom domain name
6. ✅ Enable request validation
7. ✅ Add database integration (DynamoDB, RDS)

## Documentation

- **Module Docs**: See [../../README.md](../../README.md)
- **Best Practices**: See [../../BEST_PRACTICES.md](../../BEST_PRACTICES.md)
- **AWS API Gateway**: https://docs.aws.amazon.com/apigateway/
- **AWS Lambda**: https://docs.aws.amazon.com/lambda/

---

**Status**: ✅ Working Example  
**Last Updated**: 2024  
**Tested With**: Terraform 1.0+, AWS Provider 5.0+
