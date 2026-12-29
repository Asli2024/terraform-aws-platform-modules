# SNS Advanced Example

This example demonstrates advanced SNS features:

## Features Demonstrated

1. **FIFO Topic with Encryption**: Creates an ordered message topic with KMS encryption
2. **Multiple Subscriptions**: Demonstrates SQS and Lambda subscriptions
3. **Content-Based Deduplication**: Prevents duplicate messages in FIFO topics
4. **Delivery Policy**: Custom retry and delivery configuration for HTTP subscriptions
5. **Filter Policies**: Route specific message types to different subscribers
6. **Email Subscriptions**: Direct email notifications with filtering
7. **KMS Encryption**: Encryption at rest using the AWS-managed SNS key

## Setup

Before running this example, create a placeholder Lambda zip file:

```bash
cd advanced
mkdir -p lambda_package
echo 'def handler(event, context):
    print(f"Received event: {event}")
    return {"statusCode": 200}' > lambda_package/index.py
cd lambda_package && zip -r ../lambda_function.zip . && cd ..
rm -rf lambda_package
```

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Outputs

- `events_topic_arn`: ARN of the FIFO events topic
- `alerts_topic_arn`: ARN of the alerts topic
- `notifications_topic_arn`: ARN of the notifications topic
- `sqs_queue_arn`: ARN of the SQS queue subscribed to events
- `lambda_function_arn`: ARN of the Lambda function

## Notes

- The email subscription requires manual confirmation via the confirmation email
- FIFO topics guarantee message ordering within message groups
- Publishers require appropriate KMS permissions; some AWS service publishers
  require a customer-managed key and are incompatible with this configuration.
- Filter policies use JSON attribute matching
