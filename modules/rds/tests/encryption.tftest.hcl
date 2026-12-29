mock_provider "aws" {}

variables {
  identifier                 = "example-postgres"
  db_name                    = "exampledb"
  vpc_id                     = "vpc-0123456789abcdef0"
  private_subnet_ids         = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  allowed_security_group_ids = []
}

run "aws_managed_encryption" {
  command = plan

  assert {
    condition     = aws_db_instance.this.storage_encrypted
    error_message = "The database must enable storage encryption."
  }
}
