mock_provider "aws" {}

variables {
  table_name = "example-table"
  hash_key   = "id"
}

run "aws_managed_encryption" {
  command = plan

  assert {
    condition     = aws_dynamodb_table.dictionary_words.server_side_encryption[0].enabled
    error_message = "The table must enable KMS encryption."
  }
}
