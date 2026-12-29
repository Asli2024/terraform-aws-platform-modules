# Replace every placeholder with an existing resource in your AWS account.
aws_region = "us-east-1"
image      = "123456789012.dkr.ecr.us-east-1.amazonaws.com/example-web:replace-with-unique-tag"

private_subnet_ids = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
security_group_id  = "sg-0123456789abcdef0"

execution_role_arn          = "arn:aws:iam::123456789012:role/ecsTaskExecutionRole"
task_role_arn               = "arn:aws:iam::123456789012:role/exampleEcsTaskRole"
codedeploy_service_role_arn = "arn:aws:iam::123456789012:role/exampleCodeDeployRole"

target_group_arn             = "arn:aws:elasticloadbalancing:us-east-1:123456789012:targetgroup/example-blue/0123456789abcdef"
replacement_target_group_arn = "arn:aws:elasticloadbalancing:us-east-1:123456789012:targetgroup/example-green/0123456789abcdef"
production_listener_arn      = "arn:aws:elasticloadbalancing:us-east-1:123456789012:listener/app/example/0123456789abcdef/0123456789abcdef"

environment_variables = {
  EXAMPLE_SETTING = "example"
}

# Optional existing secrets, SNS topics, and additional rollback alarms.
# secrets = {
#   API_TOKEN = "arn:aws:secretsmanager:us-east-1:123456789012:secret:example-abcdef"
# }
# alarm_actions          = ["arn:aws:sns:us-east-1:123456789012:example-alerts"]
# deployment_alarm_names = ["example-extra-rollback-alarm"]