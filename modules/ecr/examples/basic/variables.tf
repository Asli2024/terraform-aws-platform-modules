variable "repository_name" {
  description = "The name of the ECR repository"
  type        = string
  default     = "my-ecr-repo"
}

variable "image_tag_mutability" {
  description = "The tag mutability setting for the repository"
  type        = string
  default     = "MUTABLE"
}

variable "region" {
  description = "The AWS region to create resources in"
  type        = string
  default     = "eu-west-2"
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
}
