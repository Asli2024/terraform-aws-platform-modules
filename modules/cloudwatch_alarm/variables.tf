variable "environment" {
  description = "Environment name (e.g. dev, pre, prod)"
  type        = string
  default     = ""
}

variable "alarm_email" {
  description = "Email address to receive CloudWatch alarm notifications (must confirm subscription)"
  type        = list(string)
  default     = []
}

variable "cluster_name" {
  description = "ECS cluster name"
  type        = string
  default     = ""
}

variable "service_name" {
  description = "ECS service name"
  type        = string
  default     = ""
}

variable "desired_count" {
  description = "Desired task count for ECS service (used as threshold for running tasks alarm)"
  type        = number
  default     = 1
}

variable "alb_arn_suffix" {
  description = "ALB ARN suffix (app/.../...) required for CloudWatch ALB metrics"
  type        = string
  default     = ""
}

variable "target_group_arn_suffix" {
  description = "Target group ARN suffix (targetgroup/.../...) required for CloudWatch target group metrics"
  type        = string
  default     = ""
}

variable "alb_5xx_threshold" {
  description = "ALB target 5XX threshold (Sum over period)"
  type        = number
  default     = 0
}

variable "alb_5xx_period_seconds" {
  description = "ALB target 5XX period in seconds"
  type        = number
  default     = 300
}

variable "alb_5xx_evaluation_periods" {
  description = "ALB target 5XX evaluation periods"
  type        = number
  default     = 1
}

variable "alb_unhealthy_threshold" {
  description = "Unhealthy host count threshold"
  type        = number
  default     = 1
}

variable "alb_unhealthy_period_seconds" {
  description = "Unhealthy host count period in seconds"
  type        = number
  default     = 300
}

variable "alb_unhealthy_evaluation_periods" {
  description = "Unhealthy host count evaluation periods"
  type        = number
  default     = 1
}

variable "alb_latency_threshold_seconds" {
  description = "TargetResponseTime threshold in seconds (Average)"
  type        = number
  default     = 1
}

variable "alb_latency_period_seconds" {
  description = "Latency alarm period in seconds"
  type        = number
  default     = 300
}

variable "alb_latency_evaluation_periods" {
  description = "Latency alarm evaluation periods"
  type        = number
  default     = 2
}

variable "ecs_tasks_period_seconds" {
  description = "ECS running tasks alarm period in seconds"
  type        = number
  default     = 60
}

variable "ecs_tasks_evaluation_periods" {
  description = "ECS running tasks alarm evaluation periods"
  type        = number
  default     = 1
}

variable "rds_instance_identifier" {
  description = "RDS instance identifier"
  type        = string
  default     = ""
}

variable "rds_free_storage_space_threshold" {
  description = "RDS free storage space threshold"
  type        = number
  default     = 10737418240 # 10 GB
}

variable "rds_free_storage_space_period_seconds" {
  description = "RDS free storage space period in seconds"
  type        = number
  default     = 300
}

variable "rds_free_storage_space_evaluation_periods" {
  description = "RDS free storage space evaluation periods"
  type        = number
  default     = 1
}

variable "rds_freeable_memory_threshold" {
  description = "RDS freeable memory threshold"
  type        = number
  default     = 1073741824 # 1 GB
}

variable "rds_freeable_memory_period_seconds" {
  description = "RDS freeable memory period in seconds"
  type        = number
  default     = 300
}

variable "rds_freeable_memory_evaluation_periods" {
  description = "RDS freeable memory evaluation periods"
  type        = number
  default     = 1
}

variable "rds_cpu_utilization_threshold" {
  description = "RDS CPU utilization threshold"
  type        = number
  default     = 80
}

variable "rds_cpu_utilization_period_seconds" {
  description = "RDS CPU utilization period in seconds"
  type        = number
  default     = 300
}

variable "rds_cpu_utilization_evaluation_periods" {
  description = "RDS CPU utilization evaluation periods"
  type        = number
  default     = 1
}

variable "rds_cpu_evaluation_periods" {
  description = "RDS CPU evaluation periods"
  type        = number
  default     = 1
}

variable "rds_cpu_period_seconds" {
  description = "RDS CPU period in seconds"
  type        = number
  default     = 300
}

variable "rds_cpu_threshold" {
  description = "RDS CPU threshold"
  type        = number
  default     = 80
}
