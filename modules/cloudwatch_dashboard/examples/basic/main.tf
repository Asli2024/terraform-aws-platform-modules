module "cloudwatch_dashboard" {
  source = "../.."

  environment             = var.environment
  alarm_email             = var.alarm_email
  dashboard_name          = var.dashboard_name
  region                  = var.region
  cluster_name            = var.cluster_name
  service_name            = var.service_name
  alb_arn_suffix          = var.alb_arn_suffix
  target_group_arns       = var.target_group_arns
  rds_instance_identifier = var.rds_instance_identifier
}
