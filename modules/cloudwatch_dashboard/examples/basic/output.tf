output "dashboard_name" {
  description = "CloudWatch dashboard name."
  value       = module.cloudwatch_dashboard.dashboard_name
}

output "sns_topic_arn" {
  description = "SNS topic ARN to pass to monitoring modules as an alarm action."
  value       = module.cloudwatch_dashboard.sns_topic_arn
}
