variable "project_name" {
  description = "Project name used for naming and tagging the example resources."
  type        = string
}

variable "environment" {
  description = "Deployment environment for the example."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, or prod."
  }
}

variable "region" {
  description = "AWS region where the example resources will be deployed."
  type        = string
}

variable "common_tags" {
  description = "Default tags applied by the AWS provider to all resources."
  type        = map(string)
}

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "public_subnet_cidr_blocks" {
  description = "Public subnet CIDR blocks."
  type        = list(string)
}

variable "private_subnet_cidr_blocks" {
  description = "Private subnet CIDR blocks."
  type        = list(string)
}

variable "enable_nat_gateway" {
  description = "Whether to create NAT Gateway."
  type        = bool
}

variable "nat_gateway_public_subnet_key" {
  description = "Public subnet key for NAT Gateway placement; empty uses first public subnet."
  type        = string
  default     = ""
}

variable "enable_vpc_flow_logs" {
  description = "Whether to create VPC Flow Logs and related resources."
  type        = bool
}

variable "vpc_flow_logs_encryption_mode" {
  description = "Flow logs encryption mode: AWS_MANAGED or CUSTOMER_MANAGED."
  type        = string

  validation {
    condition     = contains(["AWS_MANAGED", "CUSTOMER_MANAGED"], var.vpc_flow_logs_encryption_mode)
    error_message = "vpc_flow_logs_encryption_mode must be AWS_MANAGED or CUSTOMER_MANAGED."
  }
}

variable "vpc_flow_log_role_name" {
  description = "IAM role name for VPC Flow Logs."
  type        = string
}
