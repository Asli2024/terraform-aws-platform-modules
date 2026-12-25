variable "table_name" {
  description = "Name of the DynamoDB table"
  type        = string
}

variable "enable_kms_encryption" {
  description = "Whether to enable customer-managed KMS encryption for the DynamoDB table"
  type        = bool
  default     = true
}

variable "kms_key_arn" {
  description = "Optional ARN of an existing customer-managed KMS key. When null and KMS encryption is enabled, the module creates a key"
  type        = string
  default     = null
}

variable "deletion_window_in_days" {
  description = "The waiting period before a module-created KMS key is deleted"
  type        = number
  default     = 7
}

variable "hash_key" {
  description = "Hash key for the DynamoDB table"
  type        = string
  default     = ""
}
