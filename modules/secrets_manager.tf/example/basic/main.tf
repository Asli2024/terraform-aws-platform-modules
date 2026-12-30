module "secret" {
  source = "../.."

  project_name          = var.project_name
  environment           = var.environment
  secret_name_suffix    = "application"
  description           = "Example application secret encrypted with the AWS managed Secrets Manager KMS key."
  create_secret_version = var.create_secret_version
  secret_string         = var.secret_string

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Example     = "basic"
  }
}
