variable "aws_region" {
  description = "AWS region containing the existing deployment prerequisites."
  type        = string
}

variable "cluster_name" {
  description = "Name of the ECS cluster to create."
  type        = string
  default     = "ecs-blue-green-example"
}

variable "service_name" {
  description = "Name of the ECS service to create."
  type        = string
  default     = "ecs-blue-green-example"
}

variable "family" {
  description = "ECS task definition family and CloudWatch log group suffix."
  type        = string
  default     = "ecs-blue-green-example"
}

variable "image" {
  description = "ARM64-compatible container image serving HTTP on port 80; use an immutable digest or unique tag."
  type        = string
}

variable "execution_role_arn" {
  description = "Existing ECS task execution IAM role ARN, including image-pull and CloudWatch Logs permissions."
  type        = string
}

variable "task_role_arn" {
  description = "Existing IAM role ARN assumed by the application container."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for Fargate tasks, with connectivity to required AWS services and the image registry."
  type        = list(string)
}

variable "security_group_id" {
  description = "Existing task security group ID allowing ALB traffic on port 80 and required outbound traffic."
  type        = string
}

variable "target_group_arn" {
  description = "Existing initial ALB target group ARN; the production listener must initially forward to it."
  type        = string
}

variable "replacement_target_group_arn" {
  description = "Existing second ALB target group ARN for the replacement task set."
  type        = string
}

variable "production_listener_arn" {
  description = "Existing ALB production listener ARN."
  type        = string
}

variable "codedeploy_service_role_arn" {
  description = "Existing CodeDeploy service role ARN with ECS, ALB, CloudWatch and iam:PassRole permissions."
  type        = string
}

variable "deployment_alarm_names" {
  description = "Optional additional CloudWatch alarm names used to stop and roll back deployments."
  type        = list(string)
  default     = []
}

variable "environment_variables" {
  description = "Non-secret environment variables for the application container."
  type        = map(string)
  default     = {}
}

variable "secrets" {
  description = "Optional container environment variable names mapped to Secrets Manager or SSM parameter ARNs."
  type        = map(string)
  default     = {}
}

variable "alarm_actions" {
  description = "Optional SNS topic ARNs for alarm and deployment failure notifications."
  type        = list(string)
  default     = []
}