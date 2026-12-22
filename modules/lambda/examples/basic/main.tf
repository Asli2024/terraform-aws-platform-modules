data "archive_file" "hello" {
  type        = "zip"
  source_file = "${path.module}/app.py"
  output_path = "${path.module}/function.zip"
}

data "aws_iam_policy_document" "s3_read" {
  statement {
    sid       = "ReadConfiguredBucketObjects"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["${var.s3_bucket_arn}/*"]
  }
}

module "lambda" {
  source = "../.."

  function_name          = var.function_name
  runtime                = var.runtime
  handler                = var.handler
  package_path           = data.archive_file.hello.output_path
  subnet_ids             = var.private_subnet_ids
  security_group_ids     = var.lambda_security_group_ids
  additional_policy_arns = var.additional_policy_arns
  custom_policy_json     = data.aws_iam_policy_document.s3_read.json
  environment_variables  = var.environment_variables

  tags = {
    ManagedBy = "Terraform"
    Example   = "basic"
  }
}
