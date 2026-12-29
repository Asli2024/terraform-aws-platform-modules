variable "region" {
  description = "AWS Region containing the existing VPC and subnet prerequisites."
  type        = string
}

variable "identifier" {
  description = "Unique RDS instance identifier."
  type        = string
  default     = "example-postgres"
}

variable "db_name" {
  description = "Name of the initial PostgreSQL database."
  type        = string
  default     = "exampledb"
}

variable "vpc_id" {
  description = "VPC containing the database subnets and client security groups."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private database subnet IDs in at least two Availability Zones."
  type        = list(string)
}

variable "allowed_security_group_ids" {
  description = "Existing client security groups permitted to connect on PostgreSQL port 5432."
  type        = list(string)
}

variable "engine_version" {
  description = "PostgreSQL engine version available in the selected Region."
  type        = string
  default     = "17"
}

variable "instance_class" {
  description = "RDS instance class available for the selected PostgreSQL version and Region."
  type        = string
  default     = "db.t4g.small"
}

variable "multi_az" {
  description = "Enable a standby database in another Availability Zone."
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Protect the database against deletion; disable and apply before deliberately destroying."
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Skip the final database snapshot on deletion; only appropriate for disposable environments."
  type        = bool
  default     = false
}

variable "alarm_actions" {
  description = "Optional existing SNS topic ARNs for RDS alarms and event subscriptions."
  type        = list(string)
  default     = []
}

variable "common_tags" {
  description = "Tags applied by the AWS provider to supported resources."
  type        = map(string)
  default = {
    Example   = "rds-basic"
    ManagedBy = "Terraform"
  }
}