variable "table_name" {
  description = "Name of the DynamoDB table"
  type        = string
}

variable "deletion_window_in_days" {
  description = "The waiting period before the KMS key is deleted"
  type        = number
  default     = 7
}

variable "hash_key" {
  description = "Hash key for the DynamoDB table"
  type        = string
  default     = ""
}
