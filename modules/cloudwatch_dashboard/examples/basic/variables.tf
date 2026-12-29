variable "rds_instance_identifier" {
  description = "Optional RDS instance identifier for database widgets."
  type        = string
  default     = null
}

variable "environment" {
  description = "Environment used to name the alarm notification topic."
  type        = string
}

variable "dashboard_name" {
  description = "Name of the CloudWatch dashboard."
  type        = string
  default     = "example-platform-dashboard"
}

variable "alarm_email" {
  description = "Email addresses to subscribe to the SNS alarm topic; subscriptions require confirmation."
  type        = list(string)
  default     = []
}

variable "region" {
  description = "AWS region for the dashboard"
  type        = string
}

variable "cluster_name" {
  description = "ECS cluster name for the dashboard"
  type        = string
}

variable "service_name" {
  description = "ECS service name for the dashboard"
  type        = string
}

variable "alb_arn_suffix" {
  description = "ALB ARN suffix for the dashboard"
  type        = string
}

variable "target_group_arns" {
  description = "Map of blue and green target group names to full target group ARNs."
  type        = map(string)
}

variable "common_tags" {
  description = "Common tags for the AWS resources"
  type        = map(string)
  default     = {}
}
