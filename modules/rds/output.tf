output "address" {
  description = "Host name the application connects to"
  value       = aws_db_instance.this.address
}

output "port" {
  description = "Database port"
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Name of the first database"
  value       = aws_db_instance.this.db_name
}

output "main_user_secret_arn" {
  description = "Secrets Manager secret holding the username and password"
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}

output "security_group_id" {
  description = "Security group attached to the database"
  value       = aws_security_group.this.id
}

output "identifier" {
  description = "Instance identifier, for the dashboard"
  value       = aws_db_instance.this.identifier
}
