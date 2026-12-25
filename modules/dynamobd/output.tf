output "table_name" {
  description = "Name of the DynamoDB table"
  value       = aws_dynamodb_table.dictionary_words.name
}

output "table_arn" {
  description = "ARN of the DynamoDB table"
  value       = aws_dynamodb_table.dictionary_words.arn
}

output "table_id" {
  description = "Name of the DynamoDB table (same as table_name)"
  value       = aws_dynamodb_table.dictionary_words.id
}

output "kms_key_id" {
  description = "ID of the KMS key used for encryption, or null when disabled/external ARN is not key-based"
  value = var.enable_kms_encryption ? (
    local.create_dynamodb_kms_key ? aws_kms_key.dynamodb[0].key_id : (
      var.kms_key_arn != null ? try(element(split("/", var.kms_key_arn), length(split("/", var.kms_key_arn)) - 1), null) : null
    )
  ) : null
}

output "kms_key_arn" {
  description = "ARN of the KMS key used for encryption, or null when KMS encryption is disabled"
  value       = local.dynamodb_kms_key_arn
}

output "stream_arn" {
  description = "ARN of the DynamoDB stream"
  value       = aws_dynamodb_table.dictionary_words.stream_arn
}

output "stream_label" {
  description = "A timestamp, in ISO 8601 format, for this stream"
  value       = aws_dynamodb_table.dictionary_words.stream_label
}

