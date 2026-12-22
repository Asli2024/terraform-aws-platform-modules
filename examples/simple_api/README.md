# Simple API Gateway Example

This example creates a basic API Gateway without Lambda integration.

## Usage

```bash
cd examples/simple_api
terraform init
terraform plan
terraform apply
```

## What This Creates

- API Gateway REST API
- CloudWatch logging enabled
- CloudWatch alarms for monitoring
- Deployment stage

## Outputs

```
invoke_url = "https://<api-id>.execute-api.<region>.amazonaws.com/prod"
```

## Next Steps

1. Add Lambda integrations using `lambda_integration_configs` variable
2. Configure CORS if needed
3. Set up API keys for access control
4. Enable X-Ray tracing for debugging
