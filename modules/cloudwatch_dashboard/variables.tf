variable "environment" {
  description = "Environment name, used in the SNS topic name"
  type        = string
}

variable "alarm_email" {
  description = "Email addresses that receive alarms"
  type        = list(string)
}

variable "dashboard_name" {
  description = "Name of the CloudWatch dashboard"
  type        = string
}

variable "region" {
  description = "AWS region of the metrics"
  type        = string
}

variable "cluster_name" {
  description = "ECS cluster name"
  type        = string
}

variable "service_name" {
  description = "ECS service name"
  type        = string
}

variable "alb_arn_suffix" {
  description = "ALB ARN suffix, for example app/my-alb/50dc6c495c0c9188"
  type        = string
}

variable "target_group_arns" {
  description = "Target group ARNs by name, with keys blue and green"
  type        = map(string)
}

variable "rds_instance_identifier" {
  description = "RDS instance identifier. Leave null to hide the database section"
  type        = string
  default     = null
}
