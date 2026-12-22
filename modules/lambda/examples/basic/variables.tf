variable "aws_region" {
  description = "AWS region to deploy the Lambda function into."
  type        = string
  default     = "us-east-1"
}

variable "function_name" {
  description = "Name of the Lambda function."
  type        = string
}

variable "runtime" {
  description = "Lambda runtime."
  type        = string
  default     = "python3.12"
}

variable "handler" {
  description = "Function entrypoint in the deployment package."
  type        = string
  default     = "app.handler"
}

variable "private_subnet_ids" {
  description = "IDs of private subnets in the target VPC."
  type        = list(string)
}

variable "lambda_security_group_ids" {
  description = "Security group IDs to associate with the function in the VPC."
  type        = list(string)
}

variable "additional_policy_arns" {
  description = "Additional managed policy ARNs to attach to the Lambda execution role."
  type        = list(string)
  default     = []
}

variable "s3_bucket_arn" {
  description = "ARN of the S3 bucket whose objects the Lambda function can read."
  type        = string
}

variable "environment_variables" {
  description = "Environment variables available to the Lambda function."
  type        = map(string)
  default     = {}
}
