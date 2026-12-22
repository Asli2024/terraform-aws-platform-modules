# Lambda API Example

This example creates an API Gateway with Lambda function integrations.

## Usage

```bash
cd examples/lambda_api
terraform init
terraform plan
terraform apply
```

## What This Creates

- API Gateway with Lambda integrations
- Two Lambda functions (GET and POST)
- CloudWatch logging and monitoring
- Automatic Lambda permissions

## Lambda Functions

The example includes:
- `GET /users` - List users
- `POST /users` - Create user

## Lambda Handler Example

```python
def handler(event, context):
    if event['httpMethod'] == 'GET':
        return {
            'statusCode': 200,
            'body': json.dumps({'users': ['user1', 'user2']})
        }
    elif event['httpMethod'] == 'POST':
        return {
            'statusCode': 201,
            'body': json.dumps({'id': 'new-user'})
        }
```

## Outputs

```
invoke_url = "https://<api-id>.execute-api.<region>.amazonaws.com/prod"
```

## Test API

```bash
# Get users
curl https://<api-id>.execute-api.<region>.amazonaws.com/prod/users

# Create user
curl -X POST https://<api-id>.execute-api.<region>.amazonaws.com/prod/users \
  -H "Content-Type: application/json" \
  -d '{"name": "John"}'
```

## Next Steps

1. Add more endpoints
2. Configure CORS for browser access
3. Add API key authentication
4. Enable X-Ray tracing
5. Set up request validation
