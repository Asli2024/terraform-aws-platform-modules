variable "domain_name" {
  description = "Domain or subdomain that Route 53 will manage"
  type        = string
}

variable "region" {
  description = "AWS region to deploy resources"
  type        = string
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
}
