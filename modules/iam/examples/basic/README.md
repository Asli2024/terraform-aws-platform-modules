# IAM role with a custom policy

This example creates an IAM role that EC2 instances can assume. It attaches the
AWS-managed `AmazonSSMManagedInstanceCore` policy and a custom policy generated
from `aws_iam_policy_document`. The custom policy grants read access only to one
existing S3 bucket and its objects.

1. Replace `s3_bucket_arn` in `example.tfvars` with an existing bucket ARN.
2. Configure AWS credentials for an account where IAM and S3 permissions are
   available.
3. Run the example:

```shell
terraform init
terraform plan -var-file=example.tfvars
terraform apply -var-file=example.tfvars
```

The IAM module receives the custom policy as a JSON string through
`custom_policy_document` and creates and attaches it when
`create_custom_policy` is `true`.
