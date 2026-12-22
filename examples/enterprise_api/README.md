# Enterprise API Example

This example demonstrates a production-ready API Gateway with advanced features.

## Features

- Multiple Lambda integrations
- CORS configuration for web apps
- X-Ray tracing for debugging
- Comprehensive logging
- API key authentication
- Throttling configuration
- CloudWatch alarms and monitoring
- Production environment settings

## Usage

```bash
cd examples/enterprise_api
terraform init
terraform plan
terraform apply
```

## API Endpoints

- `GET /api/v1/products` - List products (public)
- `GET /api/v1/products/{id}` - Get product (public)
- `POST /api/v1/orders` - Create order (authenticated)
- `GET /admin/users` - List users (admin, API key required)

## Environment Separation

The example shows how to deploy to multiple environments:

```bash
# Development
terraform workspace new dev
terraform apply -var-file=dev.tfvars

# Production
terraform workspace new prod
terraform apply -var-file=prod.tfvars
```

## Outputs

```
invoke_url = "https://<api-id>.execute-api.<region>.amazonaws.com/prod"
error_alarm_arn = "arn:aws:cloudwatch:..."
throttling_alarm_arn = "arn:aws:cloudwatch:..."
```

## Monitoring

CloudWatch metrics available:
- API calls per minute
- Error rates
- Latency percentiles (p50, p90, p99)
- Throttled requests
- Cache hit/miss ratio

## Deployment

```bash
# Plan changes
terraform plan

# Apply changes
terraform apply

# Destroy (if needed)
terraform destroy
```

## Best Practices Demonstrated

1. ✓ CORS for specific origins
2. ✓ API key authentication
3. ✓ X-Ray tracing enabled
4. ✓ Detailed CloudWatch logging
5. ✓ Throttling configured
6. ✓ Alarms for 5XX and throttling
7. ✓ Proper tagging
8. ✓ Regional endpoints
9. ✓ Environment-specific settings
10. ✓ Automatic redeployment on changes

## Scaling

To scale this API:

1. Increase Lambda concurrency
2. Add more Lambda functions
3. Use Lambda layers for shared code
4. Enable API caching
5. Use CloudFront for static content
6. Monitor and adjust throttling
7. Use DynamoDB for data persistence
8. Add VPC integration for database access

## Security

- API key required for sensitive endpoints
- CORS restricted to known origins
- IAM roles with minimal permissions
- Logging of all requests
- X-Ray tracing for security analysis
- Production policies in place
