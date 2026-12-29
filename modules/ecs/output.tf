# ---------------------------------------------------------------------------
# For dashboards and alarms
# ---------------------------------------------------------------------------

output "cluster_name" {
  description = "ECS cluster name"
  value       = aws_ecs_cluster.this.name
}

output "service_name" {
  description = "Actual ECS service name"
  value       = aws_ecs_service.this.name
}

output "log_group_name" {
  description = "CloudWatch log group for the containers"
  value       = aws_cloudwatch_log_group.ecs_log_group.name
}

output "rollback_alarm_names" {
  description = "Alarms that stop and roll back a deployment"
  value       = local.rollback_alarm_names
}

# ---------------------------------------------------------------------------
# For the deployment pipeline
# ---------------------------------------------------------------------------

output "codedeploy_app_name" {
  description = "CodeDeploy application name"
  value       = aws_codedeploy_app.this.name
}

output "codedeploy_deployment_group_name" {
  description = "CodeDeploy deployment group name"
  value       = aws_codedeploy_deployment_group.this.deployment_group_name
}

output "task_definition_arn" {
  description = "Latest task definition revision registered by Terraform. Not necessarily the one running"
  value       = aws_ecs_task_definition.this.arn
}
