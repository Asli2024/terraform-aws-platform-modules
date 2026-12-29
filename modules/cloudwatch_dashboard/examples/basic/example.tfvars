# Replace identifiers and ARNs with existing resources in the same Region.
environment             = "dev"
region                  = "us-west-2"
dashboard_name          = "example-platform-dashboard"
cluster_name            = "example-cluster"
service_name            = "example-service"
alb_arn_suffix          = "app/example-alb/0123456789abcdef"
rds_instance_identifier = "example-postgres"

target_group_arns = {
  blue  = "arn:aws:elasticloadbalancing:us-west-2:123456789012:targetgroup/example-blue/0123456789abcdef"
  green = "arn:aws:elasticloadbalancing:us-west-2:123456789012:targetgroup/example-green/0123456789abcdef"
}

# Add your own addresses; each recipient must confirm the SNS subscription.
alarm_email = []

common_tags = {
  Project   = "example"
  ManagedBy = "Terraform"
}
