output "topic_arn" {
  description = "The ARN of the SNS topic."
  value       = aws_sns_topic.this.arn
}

output "topic_name" {
  description = "The name of the SNS topic."
  value       = aws_sns_topic.this.name
}

output "topic_id" {
  description = "The ID of the SNS topic."
  value       = aws_sns_topic.this.id
}

output "topic_type" {
  description = "The type of the SNS topic (Standard or FIFO)."
  value       = local.resolved_topic_type
}

output "subscription_arns" {
  description = "Map of subscription indices to their ARNs."
  value = {
    for idx, sub in aws_sns_topic_subscription.this : idx => sub.arn
  }
}

output "feedback_role_arn" {
  description = "The ARN of the IAM role used for delivery status feedback."
  value       = try(aws_iam_role.topic_feedback[0].arn, null)
}
