locals {
  generated_secret_name = lower("${var.project_name}-${var.environment}-${var.secret_name_suffix}")
  secret_name           = coalesce(var.secret_name_override, local.generated_secret_name)
}

resource "aws_secretsmanager_secret" "this" {
  name                    = local.secret_name
  description             = var.description
  kms_key_id              = "alias/aws/secretsmanager"
  recovery_window_in_days = var.recovery_window_in_days

  tags = var.tags
}

resource "aws_secretsmanager_secret_version" "this" {
  for_each = var.create_secret_version ? { this = true } : {}

  secret_id      = aws_secretsmanager_secret.this.id
  secret_string  = var.secret_string
  secret_binary  = var.secret_binary
  version_stages = var.version_stages

  lifecycle {
    precondition {
      condition     = var.secret_string == null || var.secret_binary == null
      error_message = "Only one of secret_string or secret_binary can be provided."
    }

    precondition {
      condition     = var.secret_string != null || var.secret_binary != null
      error_message = "secret_string or secret_binary must be provided when create_secret_version is true."
    }
  }
}

resource "aws_secretsmanager_secret_policy" "this" {
  for_each = var.resource_policy != null ? { this = true } : {}

  secret_arn          = aws_secretsmanager_secret.this.arn
  policy              = var.resource_policy
  block_public_policy = true
}
