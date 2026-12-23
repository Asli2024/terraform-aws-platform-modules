output "role_name" {
  description = "Name of the example IAM role."
  value       = module.ec2_role.role_name
}

output "role_arn" {
  description = "ARN of the example IAM role."
  value       = module.ec2_role.role_arn
}
