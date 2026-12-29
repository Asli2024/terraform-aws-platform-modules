# VPC module

When enabled, VPC Flow Logs are sent to CloudWatch Logs. CloudWatch Logs
encrypts log data at rest by default using service-managed AES-256 encryption.
This is not an AWS-managed KMS key. The module does not create or associate a
KMS key or a KMS key policy. The IAM role and policies required for flow-log
delivery are still created.

The former `vpc_flow_logs_encryption_mode`, `vpc_flow_logs_kms_key_arn`, and
`vpc_flow_log_kms_key_policy_json` inputs are no longer supported; remove them
from module calls.

If upgrading a previously deployed version that created a customer-managed
key, do not apply until you have planned for key retention. Removing the key
resource from configuration would cause Terraform to schedule its deletion.
Previously ingested logs still require the original key and its permissions
until those logs expire. Preserve the key and its policy outside this module
before applying, and review the plan carefully.
