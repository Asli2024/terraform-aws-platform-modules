mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

variables {
  vpc_cidr_block         = "10.0.0.0/16"
  environment            = "test"
  vpc_flow_log_role_name = "test-flow-logs"
}

run "flow_logs_use_default_encryption" {
  command = plan

  assert {
    condition     = length(aws_cloudwatch_log_group.vpc_flow_logs) == 1 && aws_cloudwatch_log_group.vpc_flow_logs[0].kms_key_id == null
    error_message = "Flow logs must use CloudWatch Logs default encryption without a configured KMS key."
  }

  assert {
    condition     = length(aws_flow_log.main) == 1 && length(aws_iam_role.flow_log_role) == 1 && length(aws_iam_role_policy.vpc_flow_logs_to_cw) == 1
    error_message = "Enabled flow logs must retain the IAM resources required for delivery."
  }
}

run "flow_logs_disabled" {
  command = plan

  variables {
    enable_vpc_flow_logs = false
  }

  assert {
    condition     = length(aws_cloudwatch_log_group.vpc_flow_logs) == 0 && length(aws_flow_log.main) == 0 && length(aws_iam_role.flow_log_role) == 0 && length(aws_iam_role_policy.vpc_flow_logs_to_cw) == 0
    error_message = "Disabled flow logs must not create logging or delivery resources."
  }
}
