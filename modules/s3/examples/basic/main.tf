module "s3_bucket" {
  source = "../.."

  project_name  = var.project_name
  environment   = var.environment
  bucket_suffix = "data123"

  # The destination for S3 server access logs must use SSE-S3, not SSE-KMS.
  # Provide an appropriate destination when you are ready to enable access logs.
  # access_log_bucket_name = "logging-bucket-name"
  # access_log_prefix      = "s3-access/"

  # Example lifecycle configuration.
  # lifecycle_rules = [
  #   {
  #     id      = "archive-old-objects"
  #     prefix  = "logs/"
  #     enabled = true
  #     expiration_days = 365
  #     transitions = [
  #       {
  #         days          = 30
  #         storage_class = "STANDARD_IA"
  #       }
  #     ]
  #   }
  # ]

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Example     = "basic"
  }
}
