variable "aws_region" {
  description = "AWS region containing the prerequisites."
  type        = string
}

variable "name" {
  description = "Unique ALB name."
  type        = string
  default     = "ecs-blue-green-example"
}

variable "vpc_id" {
  description = "VPC containing the public subnets and ECS targets."
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnets in at least two Availability Zones."
  type        = list(string)
}

variable "security_group_ids" {
  description = "Existing security groups for the ALB."
  type        = list(string)
}

variable "certificate_arn" {
  description = "Issued ACM certificate ARN for the ALB hostname."
  type        = string
}

variable "waf_arn" {
  description = "Optional regional WAFv2 Web ACL ARN to associate with the ALB."
  type        = string
  default     = null
}

variable "access_logs" {
  description = "Optional existing S3 bucket and prefix for access logs."
  type = object({
    bucket = string
    prefix = optional(string, "")
  })
  default = null
}

variable "enable_deletion_protection" {
  description = "Protect the ALB from accidental deletion; set false and apply before destroying."
  type        = bool
  default     = false
}

variable "enable_alarms" {
  description = "Create CloudWatch alarms for ALB errors and rejected connections."
  type        = bool
  default     = true
}

variable "alarm_actions" {
  description = "Existing SNS topic ARNs for ALB alarm notifications."
  type        = list(string)
  default     = []
}

variable "elb_5xx_alarm_threshold" {
  description = "ALB-generated 5XX errors per minute above which the alarm can trigger."
  type        = number
  default     = 5
}

variable "target_connection_error_alarm_threshold" {
  description = "Failed ALB-to-target connections per minute above which the alarm can trigger."
  type        = number
  default     = 5
}