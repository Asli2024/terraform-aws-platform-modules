# Secrets Manager module

Creates an AWS Secrets Manager secret encrypted with the AWS managed `alias/aws/secretsmanager` KMS key. It can optionally create an initial secret version and attach a resource policy.

```hcl
module "application_secret" {
  source = "./modules/secrets_manager.tf"

  project_name       = "platform"
  environment        = "prod"
  secret_name_suffix    = "application"
  create_secret_version = true
  secret_string         = var.application_secret

  tags = {
    Project     = "platform"
    Environment = "prod"
    ManagedBy   = "Terraform"
  }
}
```

## Encryption

The module deliberately sets `kms_key_id` to `alias/aws/secretsmanager`, so every secret uses the AWS managed KMS key for Secrets Manager. The module does not accept a customer managed key ID.

Do not commit real secret values to `.tfvars` or other source-controlled files. Supply sensitive values through a secure Terraform workflow, environment variables, or an external secret source.
