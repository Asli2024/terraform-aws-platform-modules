output "sns_topic_arn" {
  description = "Pass this to the ECS, ALB and RDS modules as alarm_actions"
  value       = aws_sns_topic.cloudwatch_alarms.arn
}

output "dashboard_name" {
  description = "Name of the CloudWatch dashboard"
  value       = aws_cloudwatch_dashboard.main.dashboard_name
}
