# DynamoDB module encryption

Tables use the AWS-managed DynamoDB KMS key (`alias/aws/dynamodb`). AWS KMS
request charges apply. The inputs `enable_kms_encryption`, `kms_key_arn`, and
`deletion_window_in_days`, and the outputs `kms_key_id` and `kms_key_arn`, are
no longer supported.

Before upgrading an existing deployment, preserve any module-created KMS key
and its policy outside this module; otherwise Terraform may remove the policy
and schedule the key for deletion. Existing backups and other data can still
depend on the original key. Review the migration plan before applying.
