output "cluster_name" {
  description = "ECS cluster name."
  value       = module.ecs.cluster_name
}

output "service_name" {
  description = "ECS service name."
  value       = module.ecs.service_name
}

output "codedeploy_app_name" {
  description = "CodeDeploy application name."
  value       = module.ecs.codedeploy_app_name
}

output "codedeploy_deployment_group_name" {
  description = "CodeDeploy deployment group name."
  value       = module.ecs.codedeploy_deployment_group_name
}

output "task_definition_arn" {
  description = "Latest task definition ARN; use it in the CodeDeploy AppSpec."
  value       = module.ecs.task_definition_arn
}

output "rollback_alarm_names" {
  description = "CloudWatch alarms monitored by CodeDeploy."
  value       = module.ecs.rollback_alarm_names
}

output "log_group_name" {
  description = "CloudWatch log group for ECS container logs."
  value       = module.ecs.log_group_name
}
