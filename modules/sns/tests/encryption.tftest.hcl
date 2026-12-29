mock_provider "aws" {}

variables {
  project_name      = "platform"
  environment       = "dev"
  topic_name_suffix = "alerts"
}

run "aws_managed_encryption" {
  command = plan

  assert {
    condition     = aws_sns_topic.this.kms_master_key_id == "alias/aws/sns"
    error_message = "The topic must use the AWS-managed SNS KMS key."
  }
}
