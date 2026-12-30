mock_provider "aws" {}

variables {
  name                      = "test-alb"
  public_subnet_ids         = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  security_group_ids        = ["sg-0123456789abcdef0"]
  certificate_arn           = "arn:aws:acm:us-east-1:123456789012:certificate/12345678-1234-4234-9234-123456789012"
  existing_target_group_arn = "arn:aws:elasticloadbalancing:us-east-1:123456789012:targetgroup/test/0123456789abcdef"
  enable_alarms             = false
}

run "without_waf" {
  command = plan

  assert {
    condition     = length(aws_wafv2_web_acl_association.this) == 0
    error_message = "No WAF association should be created when waf_arn is omitted."
  }
}

run "with_existing_waf" {
  command = plan

  variables {
    waf_arn = "arn:aws:wafv2:us-east-1:123456789012:regional/webacl/example/12345678-1234-4234-9234-123456789012"
  }

  assert {
    condition     = length(aws_wafv2_web_acl_association.this) == 1 && aws_wafv2_web_acl_association.this[0].web_acl_arn == var.waf_arn
    error_message = "The association must use the supplied WAF Web ACL ARN."
  }
}

run "empty_waf_arn" {
  command = plan

  variables {
    waf_arn = " "
  }

  expect_failures = [var.waf_arn]
}
