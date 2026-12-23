variable "project_name" {
  description = "Project name used to generate the SNS topic name."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]*[a-z0-9]$", var.project_name))
    error_message = "Project name must use lowercase letters, numbers, and hyphens only, and must start and end with a letter or number."
  }
}

variable "environment" {
  description = "Deployment environment, such as dev, staging, or prod."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, or prod."
  }
}

variable "topic_name_suffix" {
  description = "Purpose-based suffix appended to the generated SNS topic name."
  type        = string
}

variable "topic_name_override" {
  description = "Optional complete SNS topic name that overrides the generated naming convention."
  type        = string
  default     = null
}

variable "topic_type" {
  description = "The type of SNS topic to create. Must be either 'Standard' or 'FIFO'."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "FIFO"], var.topic_type)
    error_message = "Topic type must be either 'Standard' or 'FIFO'."
  }
}

variable "display_name" {
  description = "Optional human-readable display name for the SNS topic."
  type        = string
  default     = ""
}

variable "kms_key_arn" {
  description = "Optional KMS key ARN for encrypting SNS messages at rest."
  type        = string
  default     = null
}

variable "enable_content_based_deduplication" {
  description = "Enable content-based deduplication for FIFO topics. Only applicable when topic_type is 'FIFO'."
  type        = bool
  default     = false
}

variable "fifo_topic" {
  description = "Deprecated. Use topic_type instead. Create a FIFO SNS topic."
  type        = bool
  default     = null
}

variable "subscriptions" {
  description = "List of subscriptions to create for the SNS topic."
  type = list(object({
    protocol               = string
    endpoint               = string
    endpoint_auto_confirms = optional(bool, false)
    raw_message_delivery   = optional(bool, false)
    filter_policy          = optional(string, null)
  }))
  default = []

  validation {
    condition = alltrue([
      for sub in var.subscriptions : contains(
        ["http", "https", "email", "email-json", "sms", "sqs", "lambda", "application", "firehose"],
        sub.protocol
      )
    ])
    error_message = "Subscription protocol must be one of: http, https, email, email-json, sms, sqs, lambda, application, firehose."
  }
}

variable "delivery_policy" {
  description = "Optional delivery policy JSON string for the SNS topic."
  type        = string
  default     = null
}

variable "access_policy" {
  description = "Optional access control policy JSON string for the SNS topic."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply to all resources created by this module."
  type        = map(string)
  default     = {}
}
