variable "region" {
  description = "AWS region where the example resources will be deployed."
  type        = string
  default     = "eu-west-2"
}

variable "role_name" {
  description = "Name of the EC2 IAM role."
  type        = string
  default     = "example-ec2-role"
}

variable "custom_policy_name" {
  description = "Name of the custom S3 access policy."
  type        = string
  default     = "example-ec2-s3-read-policy"
}

variable "s3_bucket_arn" {
  description = "ARN of the S3 bucket that the role may read."
  type        = string

  validation {
    condition     = can(regex("^arn:aws:s3:::[a-z0-9][a-z0-9.-]+$", var.s3_bucket_arn))
    error_message = "s3_bucket_arn must be a valid S3 bucket ARN without a trailing wildcard or object path."
  }
}
