variable "project_name" {
  description = "Project name used to generate the S3 bucket name."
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

variable "bucket_suffix" {
  description = "Purpose-based suffix appended to the generated S3 bucket name."
  type        = string
}

variable "bucket_name_override" {
  description = "Optional complete S3 bucket name that overrides the generated naming convention."
  type        = string
  default     = null
}

variable "kms_key_arn" {
  description = "Optional KMS key ARN used for SSE-KMS encryption. When null, SSE-S3 is used."
  type        = string
  default     = null
}

variable "access_log_bucket_name" {
  description = "Optional bucket name to receive access logs for this bucket. When null, access logging is disabled."
  type        = string
  default     = null
}

variable "access_log_prefix" {
  description = "Optional prefix used within the access log bucket to store this bucket's logs."
  type        = string
  default     = ""
}

variable "lifecycle_rules" {
  description = "Optional lifecycle rules to apply to the S3 bucket. Each rule supports a prefix, expiration, transitions, and noncurrent-version rules."
  type = list(object({
    id                                     = optional(string)
    enabled                                = optional(bool, true)
    prefix                                 = optional(string, null)
    abort_incomplete_multipart_upload_days = optional(number, null)
    expiration_days                        = optional(number, null)
    noncurrent_version_expiration_days     = optional(number, null)
    transitions = optional(list(object({
      days          = optional(number, null)
      storage_class = string
    })), [])
    noncurrent_version_transitions = optional(list(object({
      noncurrent_days = optional(number, null)
      storage_class   = string
    })), [])
  }))
  default = []
}

variable "tags" {
  description = "Tags to apply to all resources created by this module."
  type        = map(string)
  default     = {}
}

