variable "region" {
  description = "The AWS region to create resources in"
  type        = string
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
}
