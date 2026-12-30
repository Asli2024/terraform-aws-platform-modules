output "secret_arn" {
  description = "The ARN of the created secret."
  value       = module.secret.secret_arn
}

output "secret_name" {
  description = "The name of the created secret."
  value       = module.secret.secret_name
}
