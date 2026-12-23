variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "table_name" {
  description = "DynamoDB table name"
  type        = string
  default     = "dictionary-words"
}

variable "hash_key" {
  description = "Hash key (partition key) for the DynamoDB table"
  type        = string
  default     = "word"
}

variable "deletion_window_in_days" {
  description = "KMS key deletion window (days)"
  type        = number
  default     = 7
}
