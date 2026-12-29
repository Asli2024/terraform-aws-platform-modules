region = "eu-west-2"

common_tags = {
  ManagedBy = "Terraform"
  Example   = "cloudwatch-alarm-basic"
}
environment             = "dev"
alarm_email             = "example@example.com"
cluster_name            = "my-cluster"
service_name            = "my-service"
desired_count           = 2
alb_arn_suffix          = "alb-arn-suffix"
target_group_arn_suffix = "target-group-arn-suffix"
