# Terraform AWS Platform Modules

A collection of reusable, production-ready Terraform modules for building secure AWS platforms.

These modules are designed using platform engineering principles and are intended to be consumed by multiple AWS projects.

## S3 encryption

New objects use SSE-KMS with the AWS-managed S3 key (`alias/aws/s3`) by default,
with S3 Bucket Keys enabled. KMS charges and permissions apply. Existing objects
retain their original encryption. The former `kms_key_arn` input is no longer
supported; remove it from module calls.

The AWS-managed key cannot be shared cross-account in the same way as a
customer-managed key. This module is not suitable for S3 server access log
destination buckets, which require SSE-S3. Check integrations before changing
an existing bucket's default encryption.

---

## Design Principles

- Secure by default
- Least privilege by default
- Opinionated where organisational standards exist
- Configurable only when required
- Reusable across projects
- Production-ready
- Well documented
- Version controlled

---

## Available Modules

| Module | Description | Status |
|---------|-------------|--------|
| S3 | Creates a secure S3 bucket with enterprise defaults | ✅ v1.0.0 |

---

## Versioning

Modules are versioned using Git tags.

Example:

```hcl
module "s3" {
  source = "git::https://github.com/AsliAden/terraform-aws-platform-modules.git//modules/s3?ref=v1.0.0"
}