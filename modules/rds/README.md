# RDS module encryption

New databases use the AWS-managed RDS KMS key for storage encryption. The
former `kms_key_arn` input is no longer supported; remove it from module calls.

An existing encrypted RDS instance cannot change its KMS key in place. If it
uses a customer-managed key, plan a snapshot-copy and restore migration to the
AWS-managed key and review Terraform's replacement plan before applying.
Retain the original key and its permissions for any snapshots or backups that
still depend on it.
