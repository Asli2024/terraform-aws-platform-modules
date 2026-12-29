module "cloudwatch_alarms" {
  source      = "../terraform/modules/cloudwatch_alarm"
  environment = var.environment
  alarm_email = var.alarm_email

  cluster_name  = var.cluster_name
  service_name  = var.service_name
  desired_count = var.desired_count

  alb_arn_suffix                            = var.alb_arn_suffix
  target_group_arn_suffix                   = var.target_group_arn_suffix
  rds_instance_identifier                   = var.rds_instance_identifier
  rds_free_storage_space_threshold          = var.rds_free_storage_space_threshold
  rds_free_storage_space_period_seconds     = var.rds_free_storage_space_period_seconds
  rds_free_storage_space_evaluation_periods = var.rds_free_storage_space_evaluation_periods
  rds_freeable_memory_threshold             = var.rds_freeable_memory_threshold
  rds_freeable_memory_period_seconds        = var.rds_freeable_memory_period_seconds
  rds_freeable_memory_evaluation_periods    = var.rds_freeable_memory_evaluation_periods

}
