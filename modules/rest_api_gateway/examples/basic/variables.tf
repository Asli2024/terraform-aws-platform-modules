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

variable "api_name" {
  description = "API Gateway name"
  type        = string
  default     = "basic-api"
}
