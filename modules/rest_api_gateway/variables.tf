variable "api_name" {
  description = "Name of the API Gateway"
  type        = string
}

variable "api_description" {
  description = "Description of the API"
  type        = string
  default     = ""
}

variable "environment" {
  description = "Environment name"
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "stage_name" {
  description = "Stage name for API deployment"
  type        = string
  default     = "prod"
}

variable "enable_cloudwatch_logging" {
  description = "Enable CloudWatch logging for API Gateway"
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 30
  validation {
    condition     = contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1827, 3653], var.log_retention_days)
    error_message = "Log retention must be a valid CloudWatch value."
  }
}

variable "enable_xray_tracing" {
  description = "Enable X-Ray tracing for API Gateway"
  type        = bool
  default     = false
}

variable "enable_data_trace" {
  description = "Enable full request/response logging (use with caution in production)"
  type        = bool
  default     = false
}


variable "throttling_burst_limit" {
  description = "DEPRECATED: API throttling is configured via Usage Plans and API Keys, not at the stage level. This variable is kept for backward compatibility but is no longer used."
  type        = number
  default     = 5000
}

variable "throttling_rate_limit" {
  description = "DEPRECATED: API throttling is configured via Usage Plans and API Keys, not at the stage level. This variable is kept for backward compatibility but is no longer used."
  type        = number
  default     = 10000
}

variable "enable_cors" {
  description = "Enable CORS for the API"
  type        = bool
  default     = false
}

variable "cors_allowed_origins" {
  description = "CORS allowed origins"
  type        = list(string)
  default     = ["*"]
}

variable "cors_allowed_methods" {
  description = "CORS allowed methods"
  type        = list(string)
  default     = ["GET", "POST", "PUT", "DELETE", "OPTIONS"]
}

variable "cors_allowed_headers" {
  description = "CORS allowed headers"
  type        = list(string)
  default     = ["Content-Type", "Authorization"]
}

variable "cors_expose_headers" {
  description = "CORS expose headers"
  type        = list(string)
  default     = ["Content-Type"]
}

variable "cors_max_age" {
  description = "CORS max age in seconds"
  type        = number
  default     = 3600
}

variable "enable_request_validation" {
  description = "Enable request validation"
  type        = bool
  default     = false
}

variable "api_key_selection_expression" {
  description = "API key selection expression"
  type        = string
  default     = "$request.header.X-API-Key"
}

variable "enable_metrics" {
  description = "Enable detailed CloudWatch metrics"
  type        = bool
  default     = true
}

variable "lambda_integration_configs" {
  description = "Lambda integration configurations"
  type = map(object({
    function_arn       = string
    function_name      = string
    http_method        = string
    resource_path      = string
    authorization_type = optional(string, "NONE")
    api_key_required   = optional(bool, false)
  }))
  default = {}
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
