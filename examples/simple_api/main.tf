terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "rest_api_gateway" {
  source = "../../modules/rest_api_gateway"

  api_name        = "simple-api"
  api_description = "Simple REST API example"
  environment     = "dev"
  stage_name      = "dev"

  enable_cloudwatch_logging = true
  log_retention_days        = 7
  enable_metrics            = true

  tags = {
    Example = "SimpleAPI"
    Project = "PlatformModule"
  }
}

output "api_invoke_url" {
  description = "API Gateway invoke URL"
  value       = module.rest_api_gateway.invoke_url
}

output "api_id" {
  description = "API Gateway ID"
  value       = module.rest_api_gateway.api_id
}
