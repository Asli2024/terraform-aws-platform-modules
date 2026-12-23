# SNS Basic Example

This example demonstrates the simplest way to create an SNS topic.

## Usage

```bash
cd basic
terraform init
terraform plan
terraform apply
```

## Outputs

- `notification_topic_arn`: ARN of the created topic
- `notification_topic_name`: Name of the created topic

## Customization

Update `variables.tf` to customize:
- `aws_region`: AWS region for the topic
- `project_name`: Project identifier (used in topic name)
- `environment`: Environment (dev, staging, prod)
