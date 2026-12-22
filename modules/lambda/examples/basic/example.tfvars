function_name             = "example-function"
private_subnet_ids        = ["subnet-0123456789abcdef0"]
lambda_security_group_ids = ["sg-0123456789abcdef0"]
s3_bucket_arn             = "arn:aws:s3:::example-bucket"

environment_variables = {
  LOG_LEVEL   = "info"
  ENVIRONMENT = "dev"
}
