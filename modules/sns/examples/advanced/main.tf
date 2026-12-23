provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}

# KMS key for encryption
resource "aws_kms_key" "sns" {
  description             = "KMS key for SNS encryption"
  deletion_window_in_days = 10
  enable_key_rotation     = true

  tags = {
    Example = "AdvancedSNS"
  }
}

resource "aws_kms_alias" "sns" {
  name          = "alias/sns-${var.project_name}-${var.environment}"
  target_key_id = aws_kms_key.sns.key_id
}

# SQS Queue for subscription
resource "aws_sqs_queue" "events" {
  name                      = "${var.project_name}-events-${var.environment}"
  message_retention_seconds = 1209600

  kms_master_key_id = aws_kms_key.sns.id

  tags = {
    Example = "AdvancedSNS"
  }
}

# SNS-to-SQS policy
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

# Lambda function for direct subscription
resource "aws_iam_role" "lambda_role" {
  name = "${var.project_name}-sns-lambda-role-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })

  tags = {
    Example = "AdvancedSNS"
  }
}

resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_lambda_function" "event_processor" {
  filename      = "lambda_function.zip"
  function_name = "${var.project_name}-sns-processor-${var.environment}"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.handler"
  runtime       = "python3.11"

  source_code_hash = filebase64sha256("lambda_function.zip")

  environment {
    variables = {
      ENVIRONMENT = var.environment
    }
  }

  tags = {
    Example = "AdvancedSNS"
  }
}

# Lambda SNS invoke permission
resource "aws_lambda_permission" "sns_invoke" {
  statement_id  = "AllowExecutionFromSNS"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.event_processor.function_name
  principal     = "sns.amazonaws.com"
  source_arn    = module.events_topic.topic_arn
}

# FIFO Topic with encryption
module "events_topic" {
  source = "../../"

  project_name                       = var.project_name
  environment                        = var.environment
  topic_name_suffix                  = "events"
  topic_type                         = "FIFO"
  display_name                       = "Event Stream (FIFO)"
  kms_key_arn                        = aws_kms_key.sns.arn
  enable_content_based_deduplication = true
  subscriptions                      = []

  tags = {
    Example = "AdvancedSNS"
    Owner   = "Platform"
  }
}

# Add SQS subscription after topic creation
resource "aws_sns_topic_subscription" "events_sqs" {
  topic_arn            = module.events_topic.topic_arn
  protocol             = "sqs"
  endpoint             = aws_sqs_queue.events.arn
  raw_message_delivery = true

  depends_on = [aws_sqs_queue_policy.events]
}

# Add Lambda subscription after topic creation
resource "aws_sns_topic_subscription" "events_lambda" {
  topic_arn              = module.events_topic.topic_arn
  protocol               = "lambda"
  endpoint               = aws_lambda_function.event_processor.arn
  raw_message_delivery   = false
  endpoint_auto_confirms = false

  depends_on = [aws_lambda_permission.sns_invoke]
}

# Standard topic with delivery policy
module "alerts_topic" {
  source = "../../"

  project_name      = var.project_name
  environment       = var.environment
  topic_name_suffix = "alerts"
  display_name      = "System Alerts"
  kms_key_arn       = aws_kms_key.sns.arn

  delivery_policy = jsonencode({
    "http" : {
      "defaultHealthyRetryPolicy" : {
        "minDelayTarget" : 20,
        "maxDelayTarget" : 20,
        "numRetries" : 3,
        "numMaxDelayThresholds" : 0,
        "numNoDelayTransitions" : 0,
        "numWithDelayTransitions" : 0,
        "maxReceiveCount" : 15
      },
      "disableSubscriptionOverrides" : false
    }
  })

  tags = {
    Example = "AdvancedSNS"
    Owner   = "Platform"
  }
}

# Standard topic with email subscription and filter policy
module "notifications_topic" {
  source = "../../"

  project_name      = var.project_name
  environment       = var.environment
  topic_name_suffix = "notifications"
  display_name      = "User Notifications"
  kms_key_arn       = aws_kms_key.sns.arn

  subscriptions = [
    {
      protocol               = "email"
      endpoint               = var.notification_email
      raw_message_delivery   = false
      endpoint_auto_confirms = false
      filter_policy = jsonencode({
        "notification_type" : ["urgent", "important"]
      })
    }
  ]

  tags = {
    Example = "AdvancedSNS"
    Owner   = "Platform"
  }
}

# Outputs
output "events_topic_arn" {
  description = "ARN of the FIFO events topic"
  value       = module.events_topic.topic_arn
}

output "events_topic_name" {
  description = "Name of the FIFO events topic"
  value       = module.events_topic.topic_name
}

output "alerts_topic_arn" {
  description = "ARN of the alerts topic"
  value       = module.alerts_topic.topic_arn
}

output "notifications_topic_arn" {
  description = "ARN of the notifications topic"
  value       = module.notifications_topic.topic_arn
}

output "sqs_queue_arn" {
  description = "ARN of the SQS queue subscribed to events"
  value       = aws_sqs_queue.events.arn
}

output "lambda_function_arn" {
  description = "ARN of the Lambda function subscribed to events"
  value       = aws_lambda_function.event_processor.arn
}
