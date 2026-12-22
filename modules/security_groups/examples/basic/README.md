# Basic security group example

Creates a security group in an existing VPC with HTTPS ingress from a specified
trusted IPv4 CIDR and HTTPS egress to a specified destination IPv4 CIDR.
The example outputs the security group's ID and ARN.

Copy `example.tfvars` to `terraform.tfvars` and replace the placeholder VPC ID
and documentation-only CIDRs with values for your environment. Choose an AWS
region containing the VPC and configure AWS credentials. Then run:

```shell
terraform init
terraform plan
terraform apply
```

Only the shown HTTPS rules are configured; add other rules as needed for your
application. Security group rules do not create routes or provide connectivity.
