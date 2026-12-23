module "dynamodb" {
  source = "../../"

  table_name              = var.table_name
  hash_key                = var.hash_key
  deletion_window_in_days = var.deletion_window_in_days
}

output "table_name" {
  description = "DynamoDB table name"
  value       = module.dynamodb.table_name
}

output "table_arn" {
  description = "DynamoDB table ARN"
  value       = module.dynamodb.table_arn
}

output "kms_key_arn" {
  description = "KMS key ARN for encryption"
  value       = module.dynamodb.kms_key_arn
}

output "stream_arn" {
  description = "DynamoDB stream ARN"
  value       = module.dynamodb.stream_arn
}
