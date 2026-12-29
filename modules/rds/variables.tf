# ---------- Required: each project must set these ----------

variable "identifier" {
  description = "Database name in AWS, unique per account and region, for example orders-prod"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9]*(-[a-z0-9]+)*$", var.identifier)) && length(var.identifier) <= 50
    error_message = "identifier must be up to 50 lowercase letters, numbers and single hyphens, starting with a letter."
  }
}

variable "db_name" {
  description = "Name of the first database to create, for example orders"
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9_]{0,62}$", var.db_name))
    error_message = "db_name must start with a letter and contain only letters, numbers and underscores."
  }
}

variable "vpc_id" {
  description = "VPC for the database"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnets in at least two Availability Zones"
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "Provide at least two private subnets in different Availability Zones."
  }
}

variable "allowed_security_group_ids" {
  description = "Security groups that may connect, normally just the ECS tasks' security group"
  type        = list(string)
}

# ---------- Optional: size and version ----------

variable "engine_version" {
  description = "PostgreSQL version. A major version alone lets AWS manage minor versions"
  type        = string
  default     = "17"
}

variable "instance_class" {
  description = "Instance size"
  type        = string
  default     = "db.t4g.small"
}

variable "allocated_storage_gb" {
  description = "Starting storage in GB"
  type        = number
  default     = 20
}

variable "max_allocated_storage_gb" {
  description = "Storage can grow automatically up to this size in GB"
  type        = number
  default     = 100
}

variable "main_username" {
  description = "Administrator user name"
  type        = string
  default     = "dbadmin"
}

variable "kms_key_arn" {
  description = "KMS key for storage encryption. Uses the AWS managed key when null"
  type        = string
  default     = null
}

# ---------- Optional: protection. Defaults are for production ----------

variable "multi_az" {
  description = "Keep a standby in a second Availability Zone"
  type        = bool
  default     = true
}

variable "backup_retention_days" {
  description = "Days of automatic backups to keep"
  type        = number
  default     = 7

  validation {
    condition     = var.backup_retention_days >= 1 && var.backup_retention_days <= 35
    error_message = "backup_retention_days must be between 1 and 35."
  }
}

variable "deletion_protection" {
  description = "Block the database from being deleted"
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Delete without a final snapshot. Only use true for dev"
  type        = bool
  default     = false
}

variable "apply_immediately" {
  description = "Apply changes now instead of in the maintenance window. Can cause downtime"
  type        = bool
  default     = false
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 30
}

# ---------- Optional: alarms (used by rds_alarms.tf) ----------

variable "enable_alarms" {
  description = "Create alarms and event notifications"
  type        = bool
  default     = true
}

variable "alarm_actions" {
  description = "SNS topic ARNs to notify"
  type        = list(string)
  default     = []
}

variable "cpu_alarm_threshold" {
  description = "Average CPU percentage"
  type        = number
  default     = 80
}

variable "free_storage_alarm_gb" {
  description = "Alarm when free storage falls below this many GB"
  type        = number
  default     = 2
}

variable "free_memory_alarm_mb" {
  description = "Alarm when free memory falls below this many MB. Suits db.t4g.small"
  type        = number
  default     = 200
}

variable "connections_alarm_threshold" {
  description = "Open connections. Suits db.t4g.small, raise it for larger instances"
  type        = number
  default     = 150
}

variable "latency_alarm_ms" {
  description = "Average disk read or write time in milliseconds"
  type        = number
  default     = 50
}

variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
  default     = {}
}
