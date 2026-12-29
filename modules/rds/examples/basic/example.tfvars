# Replace the placeholder IDs with existing resources in the same VPC.
region                     = "us-east-1"
vpc_id                     = "vpc-0123456789abcdef0"
private_subnet_ids         = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
allowed_security_group_ids = ["sg-0123456789abcdef0"]

# Optional: the SNS topic must permit CloudWatch and RDS event notifications.
# alarm_actions = ["arn:aws:sns:us-east-1:123456789012:rds-alerts"]