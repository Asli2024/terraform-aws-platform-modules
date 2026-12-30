variable "name" {
  description = "ALB name, unique within the account and region."
  type        = string

  validation {
    condition     = length(var.name) >= 1 && length(var.name) <= 32 && can(regex("^[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?$", var.name)) && !startswith(lower(var.name), "internal-")
    error_message = "The ALB name must contain 1-32 alphanumeric or hyphen characters, cannot start or end with a hyphen, and cannot start with internal-."
  }
}

variable "public_subnet_ids" {
  description = "Public subnet IDs in at least two Availability Zones, with routes to an internet gateway."
  type        = list(string)

  validation {
    condition     = length(distinct(var.public_subnet_ids)) >= 2 && alltrue([for id in var.public_subnet_ids : length(trimspace(id)) > 0])
    error_message = "Provide at least two distinct, non-empty public subnet IDs."
  }
}

variable "security_group_ids" {
  description = "Existing ALB security groups allowing inbound HTTPS and HTTP redirects and outbound traffic to target ports."
  type        = list(string)

  validation {
    condition     = length(var.security_group_ids) > 0 && alltrue([for id in var.security_group_ids : length(trimspace(id)) > 0])
    error_message = "Provide at least one non-empty ALB security group ID."
  }
}

variable "enable_deletion_protection" {
  description = "Enable deletion protection for the ALB."
  type        = bool
  default     = false
}

variable "access_logs" {
  description = "Optional existing S3 bucket and prefix for ALB access logs; the bucket must have a delivery policy."
  type = object({
    bucket = string
    prefix = optional(string, "")
  })
  default = null

  validation {
    condition     = var.access_logs == null ? true : length(trimspace(var.access_logs.bucket)) > 0 && !strcontains(var.access_logs.prefix, "AWSLogs")
    error_message = "The access log bucket must be non-empty and its prefix must not contain AWSLogs."
  }
}

variable "certificate_arn" {
  description = "ARN of an ACM certificate in the ALB's region for the HTTPS listener."
  type        = string

  validation {
    condition     = length(trimspace(var.certificate_arn)) > 0
    error_message = "An ACM certificate ARN is required."
  }
}

variable "waf_arn" {
  description = "ARN of an optional regional WAFv2 Web ACL to associate with the ALB."
  type        = string
  default     = null

  validation {
    condition     = var.waf_arn == null ? true : length(trimspace(var.waf_arn)) > 0
    error_message = "waf_arn must not be empty when provided."
  }
}

variable "ssl_policy" {
  description = "ALB HTTPS security policy; verify client compatibility before changing."
  type        = string
  default     = "ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09"
}

variable "create_blue_green_target_groups" {
  description = "Create two IP target groups for ECS CodeDeploy and allow CodeDeploy to manage HTTPS listener forwarding."
  type        = bool
  default     = false
}

variable "existing_target_group_arn" {
  description = "Existing target group ARN used when blue/green target groups are not created."
  type        = string
  default     = null
}

variable "vpc_id" {
  description = "VPC ID for module-created target groups. Required for blue/green mode."
  type        = string
  default     = null

  validation {
    condition     = var.vpc_id == null ? true : length(trimspace(var.vpc_id)) > 0
    error_message = "vpc_id must not be empty."
  }
}

variable "target_port" {
  description = "Port for module-created target groups."
  type        = number
  default     = 80

  validation {
    condition     = var.target_port >= 1 && var.target_port <= 65535 && floor(var.target_port) == var.target_port
    error_message = "target_port must be an integer between 1 and 65535."
  }
}

variable "target_protocol" {
  description = "Protocol between the ALB and module-created target groups."
  type        = string
  default     = "HTTP"

  validation {
    condition     = contains(["HTTP", "HTTPS"], var.target_protocol)
    error_message = "target_protocol must be HTTP or HTTPS."
  }
}

variable "health_check_path" {
  description = "HTTP health-check path for module-created target groups."
  type        = string
  default     = "/"

  validation {
    condition     = startswith(var.health_check_path, "/")
    error_message = "health_check_path must start with /."
  }
}

variable "health_check_matcher" {
  description = "Successful HTTP status codes or range for target health checks."
  type        = string
  default     = "200"
}

variable "tags" {
  description = "Tags applied to ALB resources."
  type        = map(string)
  default     = {}
}

variable "enable_alarms" {
  description = "Create the load balancer alarms."
  type        = bool
  default     = true
}

variable "alarm_actions" {
  description = "SNS topic ARNs to notify."
  type        = list(string)
  default     = []
}

variable "elb_5xx_alarm_threshold" {
  description = "5XX errors per minute generated by the load balancer itself."
  type        = number
  default     = 5
}

variable "target_connection_error_alarm_threshold" {
  description = "Failed connections per minute from the load balancer to targets."
  type        = number
  default     = 5
}
