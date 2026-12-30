variable "project_name" {
  description = "Project name used to generate the Secrets Manager secret name."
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

variable "secret_name_suffix" {
  description = "Purpose-based suffix appended to the generated secret name."
  type        = string
}

variable "secret_name_override" {
  description = "Optional complete secret name that overrides the generated naming convention."
  type        = string
  default     = null
}

variable "description" {
  description = "Description of the secret."
  type        = string
  default     = null
}

variable "create_secret_version" {
  description = "Whether to create an initial secret version. Set to true when providing secret_string or secret_binary."
  type        = bool
  default     = false
}

variable "secret_string" {
  description = "Optional string value for the initial secret version. Do not commit real secret values to source control."
  type        = string
  default     = null
  sensitive   = true
}

variable "secret_binary" {
  description = "Optional base64-encoded binary value for the initial secret version. Cannot be used with secret_string."
  type        = string
  default     = null
  sensitive   = true
}

variable "version_stages" {
  description = "Optional staging labels attached to the initial secret version."
  type        = list(string)
  default     = []
}

variable "recovery_window_in_days" {
  description = "Number of days that Secrets Manager waits before permanently deleting the secret. Must be between 7 and 30."
  type        = number
  default     = 30

  validation {
    condition     = var.recovery_window_in_days >= 7 && var.recovery_window_in_days <= 30
    error_message = "Recovery window must be between 7 and 30 days."
  }
}

variable "resource_policy" {
  description = "Optional JSON resource policy to attach to the secret."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply to the secret."
  type        = map(string)
  default     = {}
}
