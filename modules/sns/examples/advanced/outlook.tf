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
