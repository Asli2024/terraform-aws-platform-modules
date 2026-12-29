# Private PostgreSQL RDS example

Creates a private, encrypted PostgreSQL instance using the RDS module. The
example uses the module's Multi-AZ, backup, deletion protection, logging and
alarm defaults. RDS manages the administrator password in Secrets Manager;
the example exposes the secret ARN, not its contents. Storage encryption uses
the default AWS-managed RDS KMS key.

## Prerequisites

- An existing VPC and at least two private subnets in different Availability
  Zones, with sufficient IP addresses and the necessary RDS subnet configuration.
- At least one existing client security group in the VPC. The module permits
  these groups to connect on TCP 5432. The database is not publicly accessible.
- AWS credentials with permissions for RDS, EC2 security groups, CloudWatch
  Logs, Secrets Manager, KMS and alarms. PostgreSQL 17 and `db.t4g.small`
  must be available together in your Region; adjust the example variables if
  needed.
- Optional existing SNS topics in `alarm_actions`. Without them, alarms still
  exist but do not notify. The SNS topic policy must allow CloudWatch alarm
  notifications and RDS event subscription delivery.

The parameter group requires SSL. Clients must use TLS when connecting and
should validate the RDS certificate using the appropriate AWS RDS CA bundle.
Accessing the managed secret requires appropriate IAM permissions and network
connectivity to Secrets Manager.

## Usage

Replace the placeholder resource IDs in `example.tfvars`:

```sh
terraform init
terraform plan -var-file=example.tfvars
terraform apply -var-file=example.tfvars
```

This provisions billable infrastructure, including a Multi-AZ database.
Deletion protection is enabled by default. To destroy it intentionally, set
`deletion_protection = false` and apply first. A final snapshot is created by
default; the module uses the fixed name `<identifier>-final`, so an existing
snapshot with that name must be handled before deletion. For disposable
environments only, set `skip_final_snapshot = true` explicitly.
