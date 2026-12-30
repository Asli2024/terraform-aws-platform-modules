output "secret_id" {
  description = "The ID of the Secrets Manager secret."
  value       = aws_secretsmanager_secret.this.id
}

output "secret_arn" {
  description = "The ARN of the Secrets Manager secret."
  value       = aws_secretsmanager_secret.this.arn
}

output "secret_name" {
  description = "The name of the Secrets Manager secret."
  value       = aws_secretsmanager_secret.this.name
}

output "secret_version_id" {
  description = "The ID of the initial secret version, if one was created."
  value       = try(aws_secretsmanager_secret_version.this["this"].version_id, null)
}

output "kms_key_id" {
  description = "The AWS managed KMS key alias used to encrypt the secret."
  value       = aws_secretsmanager_secret.this.kms_key_id
}
