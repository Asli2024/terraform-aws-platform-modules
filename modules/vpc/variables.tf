variable "vpc_cidr_block" {
  description = "The CIDR block for the VPC"
  type        = string
  default     = ""
}

variable "enable_dns_support" {
  description = "Enable DNS support in the VPC"
  type        = bool
  default     = true
}

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames in the VPC"
  type        = bool
  default     = true
}

variable "private_subnet_cidr_blocks" {
  description = "The CIDR block for the private subnet."
  type        = list(string)
  default     = []
}

variable "public_subnet_cidr_blocks" {
  description = "The CIDR block for the public subnet."
  type        = list(string)
  default     = []
}

variable "enable_nat_gateway" {
  description = "Whether to create a NAT Gateway with an Elastic IP for private subnet outbound internet access"
  type        = bool
  default     = false

  validation {
    condition     = !var.enable_nat_gateway || length(var.public_subnet_cidr_blocks) > 0
    error_message = "At least one public subnet CIDR block is required when enable_nat_gateway is true."
  }
}

variable "nat_gateway_public_subnet_key" {
  description = "Public subnet key for NAT Gateway placement (for example: public-0). If empty, the first public subnet is used."
  type        = string
  default     = ""

  validation {
    condition     = var.nat_gateway_public_subnet_key == "" || contains([for i, _ in var.public_subnet_cidr_blocks : "public-${i}"], var.nat_gateway_public_subnet_key)
    error_message = "nat_gateway_public_subnet_key must match one of the generated public subnet keys (public-0, public-1, ...)."
  }
}

variable "enable_vpc_flow_logs" {
  description = "Whether to create VPC Flow Logs and related IAM/KMS/CloudWatch resources"
  type        = bool
  default     = true
}

variable "vpc_flow_log_role_name" {
  description = "IAM Role name for VPC Flow Logs"
  type        = string
  default     = ""
}

variable "environment" {
  description = "Environment identifier used for log group and KMS alias uniqueness"
  type        = string
  default     = ""
}

variable "vpc_flow_log_kms_key_policy_json" {
  description = "KMS Key Policy JSON for VPC Flow Logs KMS Key"
  type        = string
  default     = ""
}

variable "vpc_flow_logs_encryption_mode" {
  description = "Encryption mode for VPC Flow Logs log group: AWS_MANAGED or CUSTOMER_MANAGED"
  type        = string
  default     = "AWS_MANAGED"

  validation {
    condition     = contains(["AWS_MANAGED", "CUSTOMER_MANAGED"], var.vpc_flow_logs_encryption_mode)
    error_message = "vpc_flow_logs_encryption_mode must be AWS_MANAGED or CUSTOMER_MANAGED."
  }
}

variable "vpc_flow_logs_kms_key_arn" {
  description = "Existing customer-managed KMS key ARN to use when encryption mode is CUSTOMER_MANAGED. If empty, module creates one."
  type        = string
  default     = ""
}

variable "vpc_flow_logs_assume_role" {
  description = "IAM Assume Role Policy JSON for VPC Flow Logs Role"
  type        = string
  default     = ""
}

variable "vpc_flow_log_role_policy_json" {
  description = "The IAM policy document for the VPC Flow Log role"
  type        = string
  default     = ""
}

variable "name_prefix" {
  description = "Prefix used for Name tags on all VPC resources"
  type        = string
  default     = ""
}
