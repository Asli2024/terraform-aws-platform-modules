variable "function_name" {
  description = "Name of the Lambda function."
  type        = string
}

variable "runtime" {
  description = "Lambda runtime, such as python3.12 or nodejs22.x."
  type        = string
}

variable "handler" {
  description = "Function entrypoint in the deployment package."
  type        = string
}

variable "package_path" {
  description = "Path to the ZIP deployment package."
  type        = string
}

variable "subnet_ids" {
  description = "IDs of the VPC subnets in which Lambda can create network interfaces."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) > 0 && alltrue([for subnet_id in var.subnet_ids : trimspace(subnet_id) != ""])
    error_message = "At least one VPC subnet ID is required to deploy the Lambda function inside a VPC."
  }
}

variable "security_group_ids" {
  description = "IDs of security groups to associate with the Lambda function's VPC network interfaces."
  type        = list(string)

  validation {
    condition     = length(var.security_group_ids) > 0 && alltrue([for security_group_id in var.security_group_ids : trimspace(security_group_id) != ""])
    error_message = "At least one security group ID is required for the Lambda VPC configuration."
  }
}

variable "description" {
  description = "Description of the Lambda function."
  type        = string
  default     = null
}

variable "execution_role_name" {
  description = "Optional name for the execution role. By default, a name is generated from the function name."
  type        = string
  default     = null
}

variable "additional_policy_arns" {
  description = "Additional managed policy ARNs to attach to the Lambda execution role."
  type        = list(string)
  default     = []
}

variable "custom_policy_json" {
  description = "Optional JSON policy document to attach inline to the Lambda execution role."
  type        = string
  default     = null

  validation {
    condition     = var.custom_policy_json == null || can(jsondecode(var.custom_policy_json))
    error_message = "Custom policy must be a valid JSON policy document."
  }
}

variable "timeout" {
  description = "Maximum execution time in seconds."
  type        = number
  default     = 3

  validation {
    condition     = var.timeout >= 1 && var.timeout <= 900
    error_message = "Lambda timeout must be between 1 and 900 seconds."
  }
}

variable "memory_size" {
  description = "Amount of memory available to the function in MB."
  type        = number
  default     = 128

  validation {
    condition     = var.memory_size >= 128 && var.memory_size <= 10240
    error_message = "Lambda memory size must be between 128 and 10240 MB."
  }
}

variable "architectures" {
  description = "Instruction set architectures supported by the function."
  type        = list(string)
  default     = ["x86_64"]

  validation {
    condition     = length(var.architectures) > 0 && alltrue([for architecture in var.architectures : contains(["x86_64", "arm64"], architecture)])
    error_message = "Architectures must contain x86_64, arm64, or both."
  }
}

variable "publish" {
  description = "Whether to publish a version of the function during deployment."
  type        = bool
  default     = false
}

variable "reserved_concurrent_executions" {
  description = "Amount of reserved concurrent executions. Set to -1 for unreserved concurrency."
  type        = number
  default     = -1
}

variable "environment_variables" {
  description = "Environment variables available to the Lambda function."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags applied to the Lambda function and execution role."
  type        = map(string)
  default     = {}
}

variable "create_custom_policy" {
  description = "Whether to create a custom policy for the Lambda execution role."
  type        = bool
  default     = false
}
