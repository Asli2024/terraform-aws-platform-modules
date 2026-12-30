variable "project_name" {
  description = "Project name used for naming and tagging the example resources."
  type        = string
}

variable "environment" {
  description = "Deployment environment for the example."
  type        = string
}

variable "region" {
  description = "AWS region where the example resource will be deployed."
  type        = string
}

variable "create_secret_version" {
  description = "Whether to create an initial secret version."
  type        = bool
  default     = false
}

variable "secret_string" {
  description = "Optional secret value. Prefer setting this with TF_VAR_secret_string instead of a checked-in tfvars file."
  type        = string
  default     = null
  sensitive   = true
}

variable "common_tags" {
  description = "Default tags applied by the AWS provider to all resources."
  type        = map(string)
}
