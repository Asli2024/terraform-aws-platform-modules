locals {
  managed_rules = {
    AdminProtection        = { name = "AWS-AdminProtection", priority = 10, group = "AWSManagedRulesAdminProtectionRuleSet" }
    AmazonIpReputationList = { name = "AWS-AmazonIpReputationList", priority = 20, group = "AWSManagedRulesAmazonIpReputationList" }
    AnonymousIpList        = { name = "AWS-AnonymousIpList", priority = 30, group = "AWSManagedRulesAnonymousIpList" }
    CoreRuleSet            = { name = "AWS-CoreRuleSet", priority = 40, group = "AWSManagedRulesCommonRuleSet" }
    SQLDatabaseRuleSet     = { name = "AWS-SQLDatabaseRuleSet", priority = 50, group = "AWSManagedRulesSQLiRuleSet" }
  }
}

resource "aws_wafv2_web_acl" "this" {
  name        = var.name
  description = var.description
  scope       = var.scope

  default_action {
    allow {}
  }

  dynamic "rule" {
    for_each = local.managed_rules

    content {
      name     = rule.value.name
      priority = rule.value.priority

      override_action {
        dynamic "none" {
          for_each = var.count_only ? [] : [1]
          content {}
        }
        dynamic "count" {
          for_each = var.count_only ? [1] : []
          content {}
        }
      }

      statement {
        managed_rule_group_statement {
          name        = rule.value.group
          vendor_name = "AWS"
        }
      }

      visibility_config {
        sampled_requests_enabled   = true
        cloudwatch_metrics_enabled = true
        metric_name                = rule.key
      }
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = var.name
    sampled_requests_enabled   = true
  }
}
