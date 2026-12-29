# SNS Module

This Terraform module creates and manages AWS SNS (Simple Notification Service) topics with comprehensive features for enterprise applications.

## Features

- **Standard and FIFO Topics**: Support for both message ordering (FIFO) and standard throughput
- **Encryption**: AWS-managed KMS key `alias/aws/sns` for messages at rest
- **Subscriptions**: Flexible subscription management with support for multiple protocols
- **Delivery Policies**: Configure message delivery behavior and retry policies
- **Access Control**: Support for custom access policies
- **Delivery Status Feedback**: Automatic IAM role creation for delivery feedback
- **Content-Based Deduplication**: Optional deduplication for FIFO topics
- **Naming Convention**: Consistent naming using project name, suffix, and environment

## Usage

### Basic Standard Topic

```hcl
module "notifications" {
  source = "../../modules/sns"

  project_name       = "myapp"
  environment        = "prod"
  topic_name_suffix  = "notifications"
  display_name       = "Application Notifications"

  tags = {
    CostCenter = "Engineering"
    Owner      = "Platform"
  }
}
```

### FIFO Topic with Subscriptions

```hcl
module "ordered_events" {
  source = "../../modules/sns"

  project_name       = "myapp"
  environment        = "prod"
  topic_name_suffix  = "events"
  topic_type         = "FIFO"
  display_name       = "Ordered Event Stream"
  enable_content_based_deduplication = true

  subscriptions = [
    {
      protocol   = "sqs"
      endpoint   = aws_sqs_queue.event_processor.arn
      raw_message_delivery = true
    },
    {
      protocol   = "lambda"
      endpoint   = aws_lambda_function.event_handler.arn
    }
  ]

  tags = {
    CostCenter = "Engineering"
  }
}
```

## Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `project_name` | Project name used to generate the SNS topic name | `string` | - | yes |
| `environment` | Deployment environment (dev, staging, prod) | `string` | - | yes |
| `topic_name_suffix` | Purpose-based suffix for the topic name | `string` | - | yes |
| `topic_name_override` | Complete topic name override | `string` | `null` | no |
| `topic_type` | Topic type - Standard or FIFO | `string` | `"Standard"` | no |
| `display_name` | Human-readable display name | `string` | `""` | no |
| `enable_content_based_deduplication` | Enable deduplication for FIFO topics | `bool` | `false` | no |
| `subscriptions` | List of subscriptions | `list(object(...))` | `[]` | no |
| `delivery_policy` | Delivery policy JSON string | `string` | `null` | no |
| `access_policy` | Access control policy JSON string | `string` | `null` | no |
| `tags` | Tags to apply to resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `topic_arn` | The ARN of the SNS topic |
| `topic_name` | The name of the SNS topic |
| `topic_id` | The ID of the SNS topic |
| `topic_type` | The type of the SNS topic (Standard or FIFO) |
| `subscription_arns` | Map of subscription indices to their ARNs |
| `feedback_role_arn` | The ARN of the IAM role for delivery feedback |

## Naming Convention

Topics are named using the following pattern:

- **Standard**: `{project_name}-{topic_name_suffix}-{environment}`
- **FIFO**: `{project_name}-{topic_name_suffix}-{environment}.fifo`

Example: `myapp-notifications-prod` or `myapp-events-prod.fifo`

## Best Practices

1. **Environment-Specific Topics**: Create separate topics for each environment
2. **Encryption**: Check that publishers can use the AWS-managed SNS key
3. **Subscriptions**: Use raw message delivery for downstream systems that handle formatting
4. **Delivery Policies**: Configure appropriate retry policies based on your use case
5. **Tags**: Use consistent tags for cost allocation and resource management
6. **Naming**: Use meaningful suffixes that describe the topic's purpose

## Encryption and migration

All topics use `alias/aws/sns` for encryption at rest; KMS request charges
apply. Publishers need appropriate KMS permissions. Some AWS service
publishers require a customer-managed key policy and cannot publish using the
AWS-managed key; verify each integration before applying. This module does
not support customer-managed keys.

Remove the former `kms_key_arn` argument from module calls. Older versions
did not apply that argument. Enabling encryption can affect existing publishers;
review the plan and test message delivery. The advanced example previously
created a customer-managed key; preserve any existing key outside Terraform
before applying if it is still needed, otherwise Terraform will schedule it
for deletion. Older encrypted messages may depend on their original key.
