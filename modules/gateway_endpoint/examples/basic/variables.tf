variable "region" {
  description = "AWS region"
  type        = string
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
}

variable "interface_endpoints" {
  description = "List of interface endpoints to create"
  type        = list(string)
}

variable "vpc_id" {
  description = "VPC ID where the endpoints will be created"
  type        = string
}

variable "route_table_ids" {
  description = "List of route table IDs to associate with the endpoints"
  type        = list(string)
}
