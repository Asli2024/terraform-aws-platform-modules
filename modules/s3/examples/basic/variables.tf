variable "project_name" {
  description = "Project name used for naming and tagging the example resources."
  type        = string
}

variable "environment" {
  description = "Deployment environment for the example."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, or prod."
  }
}

variable "region" {
  description = "AWS region where the example resources will be deployed."
  type        = string
}

variable "common_tags" {
  description = "Default tags applied by the AWS provider to all resources."
  type        = map(string)
}

