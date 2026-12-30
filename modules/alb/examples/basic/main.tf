module "alb" {
  source = "../.."

  name                                    = var.name
  public_subnet_ids                       = var.public_subnet_ids
  security_group_ids                      = var.security_group_ids
  certificate_arn                         = var.certificate_arn
  waf_arn                                 = var.waf_arn
  create_blue_green_target_groups         = true
  vpc_id                                  = var.vpc_id
  target_port                             = 80
  health_check_path                       = "/"
  access_logs                             = var.access_logs
  enable_deletion_protection              = var.enable_deletion_protection
  enable_alarms                           = var.enable_alarms
  alarm_actions                           = var.alarm_actions
  elb_5xx_alarm_threshold                 = var.elb_5xx_alarm_threshold
  target_connection_error_alarm_threshold = var.target_connection_error_alarm_threshold

  tags = {
    Example   = "ecs-blue-green"
    ManagedBy = "Terraform"
  }
}
