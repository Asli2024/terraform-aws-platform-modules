mock_provider "aws" {
  mock_resource "aws_sns_topic" {
    defaults = {
      arn = "arn:aws:sns:us-west-2:123456789012:dev-cloudwatch-alarms"
    }
  }
}

variables {
  environment    = "dev"
  region         = "us-west-2"
  dashboard_name = "example-platform-dashboard"
  cluster_name   = "example-cluster"
  service_name   = "example-service"
  alb_arn_suffix = "app/example-alb/0123456789abcdef"
  target_group_arns = {
    blue  = "arn:aws:elasticloadbalancing:us-west-2:123456789012:targetgroup/example-blue/0123456789abcdef"
    green = "arn:aws:elasticloadbalancing:us-west-2:123456789012:targetgroup/example-green/0123456789abcdef"
  }
}

run "dashboard_with_rds" {
  command = apply

  variables {
    rds_instance_identifier = "example-postgres"
    alarm_email             = ["alerts@example.com"]
  }

  assert {
    condition     = output.dashboard_name == "example-platform-dashboard" && output.sns_topic_arn == "arn:aws:sns:us-west-2:123456789012:dev-cloudwatch-alarms"
    error_message = "The example must expose the dashboard name and alarm topic ARN."
  }
}

run "dashboard_without_rds" {
  command = plan

  variables {
    rds_instance_identifier = null
    alarm_email             = []
  }

  assert {
    condition     = output.dashboard_name == "example-platform-dashboard"
    error_message = "The example must support omitting the database section and email subscriptions."
  }
}
