mock_provider "aws" {}

variables {
  project_name  = "platform"
  environment   = "dev"
  bucket_suffix = "data"
}

run "aws_managed_encryption" {
  command = plan

  assert {
    condition = (
      one(one(aws_s3_bucket_server_side_encryption_configuration.this.rule).apply_server_side_encryption_by_default).sse_algorithm == "aws:kms" &&
      one(aws_s3_bucket_server_side_encryption_configuration.this.rule).bucket_key_enabled
    )
    error_message = "The bucket must use the AWS-managed S3 KMS key and an S3 Bucket Key."
  }
}
