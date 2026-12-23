output "table_name" {
  description = "DynamoDB table name"
  value       = module.dynamodb.table_name
}

output "table_arn" {
  description = "DynamoDB table ARN"
  value       = module.dynamodb.table_arn
}

output "table_id" {
  description = "DynamoDB table ID"
  value       = module.dynamodb.table_id
}

output "kms_key_id" {
  description = "KMS key ID used for encryption"
  value       = module.dynamodb.kms_key_id
}

output "kms_key_arn" {
  description = "KMS key ARN used for encryption"
  value       = module.dynamodb.kms_key_arn
}

output "stream_arn" {
  description = "DynamoDB stream ARN for change data capture"
  value       = module.dynamodb.stream_arn
}

output "stream_label" {
  description = "DynamoDB stream label (timestamp)"
  value       = module.dynamodb.stream_label
}
