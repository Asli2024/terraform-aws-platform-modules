# Lambda module

Creates an AWS Lambda function and its execution role. The function is always
configured in a VPC: provide at least one subnet ID and one security group ID.
The execution role is granted the AWS-managed `AWSLambdaVPCAccessExecutionRole`
policy so Lambda can manage VPC network interfaces and write logs.

The function package must be a ZIP file available at `package_path` when
Terraform runs. The module calculates its source code hash to detect package
changes.

## Example

The basic example includes a Python handler and uses the Archive provider to
package it automatically.

`examples/basic/app.py`:

```python
def handler(event, context):
    return {
        "statusCode": 200,
        "body": "Hello, world!",
    }
```

The handler uses the `app.handler` entrypoint and returns a simple API-style
response. The example creates the ZIP package at plan time.
The example builds an inline custom policy with the AWS provider's
`aws_iam_policy_document` data source. It grants only `s3:GetObject` on objects
in the configured bucket. The optional `additional_policy_arns` is left empty
so the example does not accidentally add broader S3 permissions.
Set `environment_variables` to a map of string values to configure Lambda
environment variables; the basic example shows values in `example.tfvars`.
Environment variable values can be stored in Terraform state and plan files.
For secrets, prefer storing them in AWS Secrets Manager or Systems Manager
Parameter Store and retrieving them at runtime with appropriate IAM permissions
and VPC connectivity.

```hcl
data "aws_iam_policy_document" "s3_read" {
  statement {
    sid       = "ReadConfiguredBucketObjects"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["${var.s3_bucket_arn}/*"]
  }
}

module "lambda" {
  source = "./modules/lambda"

  function_name      = "example-function"
  runtime            = "python3.12"
  handler            = "app.handler"
  package_path       = "build/function.zip"
  subnet_ids         = var.private_subnet_ids
  security_group_ids = [var.lambda_security_group_id]
  custom_policy_json = data.aws_iam_policy_document.s3_read.json

  environment_variables = {
    LOG_LEVEL = "info"
  }
}
```

Subnet and security group IDs must belong to the same VPC. Configure routing,
NAT, or VPC endpoints as needed for the function's outbound dependencies.
Additional application permissions can be provided through
`additional_policy_arns` for managed policies or `custom_policy_json` for a
custom inline policy document. Avoid combining a narrow custom policy with a
broader managed policy that grants overlapping permissions.
