# ---------- Required: each project must set these ----------

variable "cluster_name" {
  description = "Name of the ECS cluster"
  type        = string
}

variable "family" {
  description = "Task definition family, also used in the log group name"
  type        = string
}

variable "container_name" {
  description = "Name of the container that receives traffic"
  type        = string
}

variable "image" {
  description = "Container image. Use a unique tag or digest, not latest"
  type        = string
}

variable "container_port" {
  description = "Port the container listens on"
  type        = number
}

variable "region" {
  description = "AWS region for the container logs"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnets for the tasks, in at least two AZs"
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group attached to the tasks"
  type        = string
}

variable "execution_role_arn" {
  description = "Role ECS uses to pull the image, write logs and read secrets"
  type        = string
}

variable "task_role_arn" {
  description = "Role the application uses to call AWS services"
  type        = string
}

variable "codedeploy_service_role_arn" {
  description = "Role CodeDeploy uses to run blue/green deployments"
  type        = string
}

variable "target_group_arn" {
  description = "Primary (blue) target group ARN"
  type        = string
}

variable "replacement_target_group_arn" {
  description = "Replacement (green) target group ARN"
  type        = string
}

variable "production_listener_arn" {
  description = "ALB listener that serves production traffic"
  type        = string
}

# ---------- Optional: service and task ----------

variable "service_name" {
  description = "Name of the ECS service, used by local.service_name_effective"
  type        = string
  default     = null
}

variable "cpu" {
  description = "Fargate task CPU units"
  type        = string
  default     = "256"
}

variable "memory" {
  description = "Fargate task memory in MiB. Must be valid for the chosen CPU"
  type        = string
  default     = "512"
}

variable "cpu_architecture" {
  description = "Must match the architecture the image was built for"
  type        = string
  default     = "ARM64"

  validation {
    condition     = contains(["ARM64", "X86_64"], var.cpu_architecture)
    error_message = "cpu_architecture must be ARM64 or X86_64."
  }
}

variable "environment_variables" {
  description = "Plain text environment variables. Do not put secrets here"
  type        = map(string)
  default     = {}
}

variable "secrets" {
  description = "Environment variable name => Secrets Manager or SSM parameter ARN"
  type        = map(string)
  default     = {}
}

variable "health_check_grace_period_seconds" {
  description = "Time a new task has to start before failed health checks count"
  type        = number
  default     = 60
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 30
}

# ---------- Optional: autoscaling ----------

variable "desired_count" {
  description = "Initial number of tasks. Autoscaling manages this after creation"
  type        = number
  default     = 2
}

variable "min_capacity" {
  description = "Minimum number of tasks"
  type        = number
  default     = 2
}

variable "max_capacity" {
  description = "Maximum number of tasks"
  type        = number
  default     = 4
}

variable "cpu_target" {
  description = "Average CPU percentage that autoscaling aims for"
  type        = number
  default     = 70

  validation {
    condition     = var.cpu_target > 0 && var.cpu_target <= 100
    error_message = "cpu_target must be between 1 and 100."
  }
}

variable "scale_in_cooldown" {
  description = "Seconds to wait between scale-in actions"
  type        = number
  default     = 300
}

# ---------- Optional: deployment ----------

variable "blue_termination_wait_minutes" {
  description = "Minutes to keep the old tasks after a successful deployment"
  type        = number
  default     = 5

  validation {
    condition     = var.blue_termination_wait_minutes > 0 && var.blue_termination_wait_minutes <= 2880
    error_message = "blue_termination_wait_minutes must be between 1 and 2880, so old tasks remain for rollback."
  }
}

variable "deployment_alarm_names" {
  description = "Extra rollback alarms. The module's own 5XX alarms are included when enable_alarms is true"
  type        = list(string)
  default     = []
}

# ---------- Optional: alarms (used by alarms.tf) ----------

variable "enable_alarms" {
  description = "Create alarms. Turning this off also removes rollback on 5XX errors"
  type        = bool
  default     = true
}

variable "alarm_actions" {
  description = "SNS topic ARNs to notify"
  type        = list(string)
  default     = []
}

variable "cpu_alarm_threshold" {
  description = "Average CPU percentage. Keep this above cpu_target"
  type        = number
  default     = 85
}

variable "memory_alarm_threshold" {
  description = "Average memory percentage"
  type        = number
  default     = 85
}

variable "target_5xx_alarm_threshold" {
  description = "5XX errors per minute. Low enough to trigger on 10% of traffic"
  type        = number
  default     = 5
}

variable "latency_alarm_threshold_seconds" {
  description = "p95 response time in seconds"
  type        = number
  default     = 1
}
