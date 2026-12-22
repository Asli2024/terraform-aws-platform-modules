# REST API Gateway Module - Deployment Guide

This guide walks through deploying the complete REST API Gateway module with Lambda integration.

## Quick Start (5 Minutes)

### Prerequisites

```bash
# Check you have required tools
terraform --version        # Terraform 1.0+
aws --version             # AWS CLI v2
jq --version              # Optional, for pretty-printing JSON
```

### Deploy

```bash
# 1. Navigate to the example
cd modules/rest_api_gateway/examples/basic

# 2. Build Lambda package
cd lambda
bash build.sh
cd ..

# 3. Initialize and deploy
terraform init
terraform plan
terraform apply

# Type 'yes' when prompted
```

### Test

```bash
# Get the endpoint URL
ENDPOINT=$(terraform output -raw hello_endpoint)

# Call the API
curl "$ENDPOINT"

# Pretty print (requires jq)
curl "$ENDPOINT" | jq .
```

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                       API Gateway                           │
│  ┌────────────────────────────────────────────────────────┐ │
│  │  GET /hello                                            │ │
│  │  - API Key: Optional                                   │ │
│  │  - Auth: AWS_IAM/None                                  │ │
│  │  - X-Ray: Enabled (dev only)                           │ │
│  └────────────────────────────────────────────────────────┘ │
│                          │                                   │
│                          ▼                                   │
│  ┌────────────────────────────────────────────────────────┐ │
│  │  AWS Lambda Integration (Proxy)                        │ │
│  │  - Automatic permissions                              │ │
│  │  - Direct request/response pass-through               │ │
│  └────────────────────────────────────────────────────────┘ │
└──────────────────────────────┬─────────────────────────────┘
                               │
                ┌──────────────┴──────────────┐
                │                             │
                ▼                             ▼
         ┌────────────────┐          ┌────────────────┐
         │   AWS Lambda   │          │   CloudWatch   │
         │                │          │   - Logs       │
         │  - Handler     │          │   - Metrics    │
         │  - Python 3.11 │          │   - Alarms     │
         │  - 128 MB RAM  │          └────────────────┘
         └────────────────┘
```

## Module Files Structure

```
modules/rest_api_gateway/
├── main.tf                          # Core API Gateway resources
│   ├── aws_api_gateway_rest_api
│   ├── aws_api_gateway_resource
│   ├── aws_api_gateway_method
│   ├── aws_api_gateway_integration
│   ├── aws_api_gateway_method_settings
│   ├── aws_api_gateway_deployment
│   ├── aws_api_gateway_stage
│   ├── aws_cloudwatch_log_group
│   ├── aws_iam_role
│   ├── aws_iam_role_policy
│   └── aws_cloudwatch_metric_alarm
│
├── variables.tf                     # Input variables (20+)
│   ├── Required: api_name, environment
│   ├── Optional: enable_cors, enable_xray, etc.
│   └── Validation rules
│
├── output.tf                        # Output values (10+)
│   ├── api_id, api_name, invoke_url
│   ├── stage_name, cloudwatch_log_group_name
│   └── Regional endpoint info
│
├── data.tf                          # Data sources
│   └── AWS region and caller identity
│
├── README.md                        # Module documentation (285+ lines)
├── BEST_PRACTICES.md                # Best practices guide (450+ lines)
└── examples/
    └── basic/                       # Working example
        ├── main.tf                  # API Gateway + Lambda
        ├── variables.tf             # Example variables
        ├── outputs.tf               # Output definitions
        ├── provider.tf              # AWS provider
        ├── version.tf               # Terraform version
        ├── example.tfvars           # Example values
        ├── README.md                # Deployment instructions
        └── lambda/
            ├── index.py             # Python handler
            ├── build.sh             # Build script
            └── hello.zip            # Deployment package (generated)
```

## Deployment Steps

### Step 1: Prerequisites

Ensure you have:

```bash
# AWS credentials configured
aws sts get-caller-identity

# Terraform installed
terraform version

# Optional: jq for JSON formatting
brew install jq  # or apt-get install jq
```

### Step 2: Navigate to Example

```bash
cd modules/rest_api_gateway/examples/basic
```

### Step 3: Build Lambda Package

```bash
cd lambda
bash build.sh
cd ..
```

This creates `lambda/hello.zip` containing `index.py`.

**What it does:**
- Packages the Lambda handler code
- Creates a deployable .zip file
- Size: ~574 bytes (after compression)

**Output:**
```
📦 Creating Lambda deployment package...
  adding: index.py (deflated 51%)
✅ Created hello.zip
```

### Step 4: Initialize Terraform

```bash
terraform init
```

**What it does:**
- Downloads AWS provider (v5.0+)
- Initializes local Terraform working directory
- Creates `.terraform/` directory

**Output:**
```
Initializing the backend...
Initializing provider plugins...
- Installed hashicorp/aws v5.x.x
Terraform has been successfully initialized!
```

### Step 5: Review the Plan

```bash
terraform plan
```

**What it shows:**
- 15-20 resources to be created
- API Gateway, Lambda, IAM roles, CloudWatch logs, etc.
- No resources deleted or modified

**Expected output:**
```
Plan: 18 to add, 0 to change, 0 to destroy.
```

### Step 6: Apply the Configuration

```bash
terraform apply
```

**When prompted:**
```
Do you want to perform these actions?
  Terraform will perform the actions described above.
  Only 'yes' will be accepted to approve.
```

Type `yes` and press Enter.

**Deployment time:** 1-2 minutes

**What gets created:**
- API Gateway REST API
- /hello resource
- GET method
- Lambda integration
- API deployment
- prod stage
- CloudWatch log group
- IAM role for Lambda
- CloudWatch alarms
- X-Ray tracing config (dev only)

**Output:**
```
Apply complete! Resources: 18 added, 0 changed, 0 destroyed.

Outputs:
api_id = "abc123"
api_name = "basic-api"
hello_endpoint = "https://xyz.execute-api.us-east-1.amazonaws.com/prod/hello"
...
```

### Step 7: Get the Endpoint URL

```bash
terraform output hello_endpoint
```

**Output:**
```
https://xyz.execute-api.us-east-1.amazonaws.com/prod/hello
```

Save this URL for testing.

## Testing the Deployment

### Test 1: Call the Endpoint

```bash
# Simple request
curl https://xyz.execute-api.us-east-1.amazonaws.com/prod/hello

# Pretty print (requires jq)
curl https://xyz.execute-api.us-east-1.amazonaws.com/prod/hello | jq .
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

### Test 2: Check Lambda Logs

```bash
# View recent logs
aws logs tail /aws/lambda/basic-api-hello-world --follow

# Or use CloudWatch console
aws logs describe-log-groups | grep lambda
```

### Test 3: Check API Logs

```bash
# View API Gateway logs
aws logs tail /aws/apigateway/basic-api-dev --follow
```

### Test 4: View Metrics

```bash
# Check request count
aws cloudwatch get-metric-statistics \
  --namespace AWS/ApiGateway \
  --metric-name Count \
  --start-time 2024-01-01T00:00:00Z \
  --end-time 2024-01-02T00:00:00Z \
  --period 3600 \
  --statistics Sum
```

## Configuration Examples

### Example 1: Enable CORS

Edit `main.tf`:

```hcl
module "rest_api_gateway" {
  # ... existing config ...
  
  enable_cors           = true
  cors_allowed_origins  = ["https://app.example.com"]
  cors_allowed_methods  = ["GET", "POST", "PUT", "DELETE"]
  cors_allowed_headers  = ["Content-Type", "Authorization"]
}
```

Apply:
```bash
terraform apply
```

### Example 2: Require API Key

Edit `main.tf`:

```hcl
lambda_integration_configs = {
  hello_world = {
    # ... existing config ...
    api_key_required = true
  }
}
```

Apply and test:
```bash
terraform apply

# Call with API key
curl -H "X-API-Key: YOUR-API-KEY" \
  https://xyz.execute-api.us-east-1.amazonaws.com/prod/hello
```

### Example 3: Change Environment

Edit `variables.tf` or use `-var`:

```bash
terraform apply -var="environment=prod"
```

This creates prod-specific configuration.

### Example 4: Add Another Endpoint

Edit `main.tf`:

```hcl
# 1. Create Lambda function
resource "aws_lambda_function" "get_users" {
  filename      = "lambda/users.zip"
  function_name = "basic-api-get-users"
  role          = aws_iam_role.lambda.arn
  handler       = "index.handler"
  runtime       = "python3.11"
}

# 2. Add to module
lambda_integration_configs = {
  hello_world = { ... },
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

Apply:
```bash
terraform apply
```

New endpoint: `GET /users`

## Troubleshooting

### Issue: "terraform init" fails

**Solution:**
```bash
# Check AWS credentials
aws sts get-caller-identity

# Check AWS profile if using non-default
export AWS_PROFILE=your-profile
terraform init
```

### Issue: "lambda/hello.zip not found"

**Solution:**
```bash
cd lambda
bash build.sh
cd ..
```

### Issue: 502 Bad Gateway error

**Solution:**
1. Check Lambda logs:
   ```bash
   aws logs tail /aws/lambda/basic-api-hello-world --follow
   ```

2. Common issues:
   - Invalid JSON in response
   - Missing statusCode
   - Wrong handler format

3. Fix `lambda/index.py` and redeploy:
   ```bash
   cd lambda && bash build.sh && cd ..
   terraform apply
   ```

### Issue: No logs appearing

**Solution:**
1. Wait 1-2 minutes for logs to appear
2. Check if Lambda was invoked:
   ```bash
   aws lambda list-functions | grep hello
   ```
3. Force a request:
   ```bash
   curl https://xyz.execute-api.us-east-1.amazonaws.com/prod/hello
   ```

### Issue: Deployment hangs

**Solution:**
```bash
# Press Ctrl+C
# It's safe to cancel and retry
terraform apply
```

## Monitoring

### CloudWatch Logs

```bash
# API logs
aws logs tail /aws/apigateway/basic-api-dev --follow

# Lambda logs
aws logs tail /aws/lambda/basic-api-hello-world --follow

# Combined
aws logs tail /aws/apigateway/basic-api-dev --follow &
aws logs tail /aws/lambda/basic-api-hello-world --follow
```

### CloudWatch Metrics

```bash
# Count requests
aws cloudwatch get-metric-statistics \
  --namespace AWS/ApiGateway \
  --metric-name Count \
  --dimensions Name=ApiName,Value=basic-api \
  --start-time 2024-01-01T00:00:00Z \
  --end-time 2024-01-02T00:00:00Z \
  --period 300 \
  --statistics Sum
```

### X-Ray Tracing (Dev Only)

```bash
# View traces
aws xray get-trace-summaries \
  --start-time 2024-01-01T00:00:00Z \
  --end-time 2024-01-02T00:00:00Z
```

## Cleanup

### Destroy All Resources

```bash
terraform destroy
```

**When prompted:**
```
Do you really want to destroy all resources?
  Terraform will destroy all your managed infrastructure.
  Terraform will ask for confirmation before destroying.
```

Type `yes` and press Enter.

**What gets destroyed:**
- API Gateway
- Lambda function
- IAM roles
- CloudWatch log groups
- CloudWatch alarms
- X-Ray traces
- All related resources

**Time:** 1-2 minutes

## Best Practices Implemented

✅ **Infrastructure as Code**
- Terraform manages all resources
- Version-controlled configuration
- Repeatable deployments

✅ **Security**
- IAM roles with least privilege
- No hardcoded credentials
- Secure by default (data trace disabled)

✅ **Monitoring**
- CloudWatch logging
- Request/response metrics
- Error alarms

✅ **Performance**
- Request throttling
- Regional endpoints
- Automatic scaling

✅ **Reliability**
- Multi-AZ support (AWS managed)
- Automatic failover
- Error handling

✅ **Documentation**
- Inline comments
- README with examples
- Best practices guide

## Next Steps

1. **Add Database Integration**
   - DynamoDB for data storage
   - RDS for relational data
   - Add connection pooling

2. **Enable Authentication**
   - API Keys for simple auth
   - AWS IAM for AWS services
   - Custom authorizers for JWT

3. **Set Up CORS**
   - Enable cross-origin requests
   - Configure allowed origins
   - Handle preflight requests

4. **Add Request Validation**
   - Validate request shape
   - Validate query parameters
   - Validate headers

5. **Custom Domain**
   - Use Route 53
   - SSL/TLS certificates
   - CNAME records

6. **Multiple Environments**
   - dev (current)
   - staging
   - prod
   - Separate Lambda functions per environment

## Support

For issues or questions:

1. Check [README.md](README.md) for module documentation
2. See [BEST_PRACTICES.md](BEST_PRACTICES.md) for best practices
3. Review [example/basic/README.md](examples/basic/README.md) for example-specific details
4. Check AWS API Gateway docs: https://docs.aws.amazon.com/apigateway/

## Resources

- **Terraform AWS Provider**: https://registry.terraform.io/providers/hashicorp/aws/latest
- **AWS API Gateway**: https://docs.aws.amazon.com/apigateway/
- **AWS Lambda**: https://docs.aws.amazon.com/lambda/
- **CloudWatch**: https://docs.aws.amazon.com/cloudwatch/
- **X-Ray**: https://docs.aws.amazon.com/xray/

---

**Module Version**: 1.0  
**Last Updated**: 2024  
**Status**: ✅ Production Ready
