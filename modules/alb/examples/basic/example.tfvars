# Replace the placeholder resource identifiers before planning or applying.
aws_region         = "us-east-1"
vpc_id             = "vpc-0123456789abcdef0"
public_subnet_ids  = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
security_group_ids = ["sg-0123456789abcdef0"]
certificate_arn    = "arn:aws:acm:us-east-1:123456789012:certificate/12345678-1234-4234-9234-123456789012"

# Optional: associate an existing regional WAFv2 Web ACL.
# waf_arn = "arn:aws:wafv2:us-east-1:123456789012:regional/webacl/example/12345678-1234-4234-9234-123456789012"

# Optional: enable after configuring the bucket's ALB log delivery policy.
# access_logs = {
#   bucket = "replace-with-existing-log-bucket"
#   prefix = "alb"
# }

# Optional: supply existing SNS topics and adjust alarm thresholds for your traffic.
# alarm_actions                           = ["arn:aws:sns:us-east-1:123456789012:alb-alerts"]
# elb_5xx_alarm_threshold                 = 5
# target_connection_error_alarm_threshold = 5
# enable_alarms                           = true
# enable_deletion_protection              = true