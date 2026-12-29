output "address" {
  description = "Private PostgreSQL hostname."
  value       = module.rds.address
}

output "port" {
  description = "PostgreSQL port."
  value       = module.rds.port
}

output "db_name" {
  description = "Initial PostgreSQL database name."
  value       = module.rds.db_name
}

output "main_user_secret_arn" {
  description = "ARN of the RDS-managed administrator secret, not the secret value."
  value       = module.rds.main_user_secret_arn
}

output "security_group_id" {
  description = "Security group attached to the RDS instance."
  value       = module.rds.security_group_id
}

output "identifier" {
  description = "RDS instance identifier."
  value       = module.rds.identifier
}
