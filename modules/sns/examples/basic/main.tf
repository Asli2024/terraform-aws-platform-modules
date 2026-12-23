provider "aws" {
  region = var.aws_region
}

# Create a basic SNS topic for notifications
module "notifications_topic" {
  source = "../../"

  project_name      = var.project_name
  environment       = var.environment
  topic_name_suffix = "notifications"
  display_name      = "Application Notifications"

  tags = {
    Example = "BasicSNS"
    Owner   = "Platform"
  }
}

# Output the topic ARN
output "notification_topic_arn" {
  description = "ARN of the notifications topic"
  value       = module.notifications_topic.topic_arn
}

output "notification_topic_name" {
  description = "Name of the notifications topic"
  value       = module.notifications_topic.topic_name
}
