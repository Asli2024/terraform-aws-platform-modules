mock_provider "aws" {
  mock_resource "aws_db_instance" {
    defaults = {
      address = "example-postgres.example.us-east-1.rds.amazonaws.com"
      port    = 5432
      master_user_secret = [{
        secret_arn = "arn:aws:secretsmanager:us-east-1:123456789012:secret:example-abcdef"
      }]
    }
  }

  mock_resource "aws_security_group" {
    defaults = {
      id = "sg-0123456789abcdef0"
    }
  }
}

variables {
  region                     = "us-east-1"
  vpc_id                     = "vpc-0123456789abcdef0"
  private_subnet_ids         = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  allowed_security_group_ids = ["sg-0123456789abcdef1"]
}

run "default_instance_outputs" {
  command = apply

  assert {
    condition = (
      output.address == "example-postgres.example.us-east-1.rds.amazonaws.com" &&
      output.port == 5432 &&
      output.db_name == "exampledb" &&
      output.identifier == "example-postgres" &&
      output.security_group_id == "sg-0123456789abcdef0" &&
      output.main_user_secret_arn == "arn:aws:secretsmanager:us-east-1:123456789012:secret:example-abcdef"
    )
    error_message = "The example must expose the private database and managed secret details."
  }
}

run "optional_sns_notifications" {
  command = plan

  variables {
    alarm_actions = ["arn:aws:sns:us-east-1:123456789012:rds-alerts"]
  }
}

run "disposable_configuration" {
  command = plan

  variables {
    multi_az            = false
    deletion_protection = false
    skip_final_snapshot = true
  }
}
