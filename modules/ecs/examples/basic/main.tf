module "ecs" {
  source = "../.."

  cluster_name          = var.cluster_name
  service_name          = var.service_name
  family                = var.family
  container_name        = "web"
  image                 = var.image
  container_port        = 80
  cpu                   = "256"
  memory                = "512"
  region                = var.aws_region
  execution_role_arn    = var.execution_role_arn
  task_role_arn         = var.task_role_arn
  desired_count         = 2
  subnet_ids            = var.private_subnet_ids
  security_group_id     = var.security_group_id
  target_group_arn      = var.target_group_arn
  min_capacity          = 2
  max_capacity          = 4
  cpu_target            = 70
  environment_variables = var.environment_variables
  secrets               = var.secrets

  production_listener_arn      = var.production_listener_arn
  replacement_target_group_arn = var.replacement_target_group_arn
  codedeploy_service_role_arn  = var.codedeploy_service_role_arn
  deployment_alarm_names       = var.deployment_alarm_names
  alarm_actions                = var.alarm_actions
}
