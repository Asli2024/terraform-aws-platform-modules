# SNS Module - Quick Start Guide

## 🚀 Getting Started in 5 Minutes

### 1. Basic Topic Creation

Create a new Terraform configuration:

```hcl
# main.tf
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
  region = "us-east-1"
}

# Create a simple SNS topic
module "my_topic" {
  source = "./modules/sns"

  project_name       = "myapp"
  environment        = "dev"
  topic_name_suffix  = "notifications"
  display_name       = "My App Notifications"

  tags = {
    Owner = "DevTeam"
  }
}

# Output the topic ARN
output "topic_arn" {
  value = module.my_topic.topic_arn
}
```

Deploy it:

```bash
terraform init
terraform plan
terraform apply
```

### 2. Add a Subscription

Extend the basic topic to include an email subscription:

```hcl
module "my_topic" {
  source = "./modules/sns"

  project_name       = "myapp"
  environment        = "dev"
  topic_name_suffix  = "notifications"
  display_name       = "My App Notifications"

  subscriptions = [
    {
      protocol               = "email"
      endpoint               = "notifications@example.com"
      raw_message_delivery   = false
      endpoint_auto_confirms = false
    }
  ]

  tags = {
    Owner = "DevTeam"
  }
}
```

**Note**: Email subscriptions require manual confirmation via the subscription email.

### 3. Publish a Message

Publish a test message to your topic:

```bash
aws sns publish \
  --topic-arn "arn:aws:sns:us-east-1:123456789012:myapp-notifications-dev" \
  --message "Hello from SNS!" \
  --subject "Test Message"
```

### 4. FIFO Topic for Ordered Messages

For applications requiring message ordering:

```hcl
module "events_topic" {
  source = "./modules/sns"

  project_name       = "myapp"
  environment        = "prod"
  topic_name_suffix  = "events"
  topic_type         = "FIFO"
  display_name       = "Event Stream"
  
  enable_content_based_deduplication = true

  tags = {
    Owner = "DevTeam"
  }
}

# Publish to FIFO topic (must include MessageGroupId)
# aws sns publish \
#   --topic-arn "arn:aws:sns:us-east-1:123456789012:myapp-events-prod.fifo" \
#   --message "Ordered event" \
#   --message-group-id "group-1"
```

### 5. With Encryption

Secure your messages with KMS encryption:

```hcl
# Create KMS key
resource "aws_kms_key" "sns" {
  description             = "KMS key for SNS encryption"
  deletion_window_in_days = 10
  enable_key_rotation     = true
}

# Use key in SNS topic
module "secure_topic" {
  source = "./modules/sns"

  project_name       = "myapp"
  environment        = "prod"
  topic_name_suffix  = "sensitive"
  kms_key_arn        = aws_kms_key.sns.arn

  tags = {
    Owner = "Security"
  }
}
```

### 6. SQS Subscription

Connect to an SQS queue:

```hcl
# Create SQS queue
resource "aws_sqs_queue" "events" {
  name = "myapp-events-dev"
}

# Allow SNS to send messages to SQS
resource "aws_sqs_queue_policy" "events" {
  queue_url = aws_sqs_queue.events.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "sns.amazonaws.com"
      }
      Action   = "sqs:SendMessage"
      Resource = aws_sqs_queue.events.arn
      Condition = {
        ArnEquals = {
          "aws:SourceArn" = module.events_topic.topic_arn
        }
      }
    }]
  })
}

# Create topic with SQS subscription
module "events_topic" {
  source = "./modules/sns"

  project_name       = "myapp"
  environment        = "dev"
  topic_name_suffix  = "events"
  display_name       = "Events"

  subscriptions = [
    {
      protocol               = "sqs"
      endpoint               = aws_sqs_queue.events.arn
      raw_message_delivery   = true
      endpoint_auto_confirms = false
    }
  ]

  depends_on = [aws_sqs_queue_policy.events]
}
```

### 7. Lambda Subscription

Trigger Lambda functions on messages:

```hcl
# Lambda function
resource "aws_lambda_function" "processor" {
  filename      = "lambda_function.zip"
  function_name = "sns-processor"
  role          = aws_iam_role.lambda.arn
  handler       = "index.handler"
  runtime       = "python3.11"
}

# Permission for SNS to invoke Lambda
resource "aws_lambda_permission" "sns" {
  statement_id  = "AllowSNSInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.processor.function_name
  principal     = "sns.amazonaws.com"
  source_arn    = module.topic.topic_arn
}

# Topic with Lambda subscription
module "topic" {
  source = "./modules/sns"

  project_name       = "myapp"
  environment        = "dev"
  topic_name_suffix  = "events"

  subscriptions = [
    {
      protocol               = "lambda"
      endpoint               = aws_lambda_function.processor.arn
      raw_message_delivery   = false
      endpoint_auto_confirms = false
    }
  ]

  depends_on = [aws_lambda_permission.sns]
}
```

### 8. Message Filtering

Route specific messages to different subscribers:

```hcl
subscriptions = [
  {
    protocol      = "email"
    endpoint      = "critical@example.com"
    filter_policy = jsonencode({
      "severity" : ["critical", "high"]
    })
  },
  {
    protocol      = "email"
    endpoint      = "info@example.com"
    filter_policy = jsonencode({
      "severity" : ["low", "info"]
    })
  }
]
```

Then publish with attributes:

```bash
aws sns publish \
  --topic-arn "arn:aws:sns:us-east-1:123456789012:myapp-topic-dev" \
  --message "Critical issue detected" \
  --message-attributes '{"severity":{"DataType":"String","StringValue":"critical"}}'
```

## Common Tasks

### View Topic Details

```bash
aws sns get-topic-attributes \
  --topic-arn arn:aws:sns:us-east-1:123456789012:myapp-topic-dev
```

### List Subscriptions

```bash
aws sns list-subscriptions-by-topic \
  --topic-arn arn:aws:sns:us-east-1:123456789012:myapp-topic-dev
```

### Delete Topic

```bash
terraform destroy
# or
aws sns delete-topic --topic-arn arn:aws:sns:us-east-1:123456789012:myapp-topic-dev
```

### Confirm Email Subscription

Check your email for confirmation link and click it, or use AWS CLI:

```bash
aws sns confirm-subscription \
  --topic-arn arn:aws:sns:us-east-1:123456789012:myapp-topic-dev \
  --token <token-from-email>
```

## Troubleshooting

### Subscription Not Receiving Messages

1. **Check subscription status**: Is it confirmed?
   ```bash
   aws sns list-subscriptions-by-topic --topic-arn <TOPIC_ARN>
   ```

2. **Check permissions**: Does the target service have permissions?
   - For SQS: Verify queue policy allows SNS
   - For Lambda: Verify Lambda permission is set
   - For Email: Check confirmation email

3. **Enable delivery feedback**: Monitor failed deliveries
   - Check CloudWatch logs for the feedback IAM role

### Messages Not Delivered

1. Check message size (SNS limit: 256 KB)
2. Verify filter policies match your message attributes
3. Check if topic is encrypted but target can't decrypt
4. Review CloudWatch metrics for failures

### Topic Access Denied

1. Verify IAM permissions: `sns:Publish`, `sns:Subscribe`
2. Check KMS key permissions if encrypted
3. Review topic policy if access_policy is set

## Examples

The module includes complete working examples:

- **Basic**: Simple topic creation
  ```bash
  cd modules/sns/examples/basic
  terraform init && terraform apply
  ```

- **Advanced**: FIFO, encryption, multiple subscriptions
  ```bash
  cd modules/sns/examples/advanced
  terraform init && terraform apply
  ```

## Next Steps

1. Review [IMPLEMENTATION.md](./IMPLEMENTATION.md) for detailed features
2. Check [README.md](./README.md) for all configuration options
3. Explore examples for your use case
4. Integrate into your Terraform project

## Support

- AWS SNS Documentation: https://docs.aws.amazon.com/sns/
- Terraform AWS Provider: https://registry.terraform.io/providers/hashicorp/aws/latest
- Module README: See [README.md](./README.md)
- Implementation Guide: See [IMPLEMENTATION.md](./IMPLEMENTATION.md)
