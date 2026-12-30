locals {
  managed_rules = {
    AdminProtection        = { name = "AWS-AdminProtection", priority = 10, group = "AWSManagedRulesAdminProtectionRuleSet" }
    AmazonIpReputationList = { name = "AWS-AmazonIpReputationList", priority = 20, group = "AWSManagedRulesAmazonIpReputationList" }
    AnonymousIpList        = { name = "AWS-AnonymousIpList", priority = 30, group = "AWSManagedRulesAnonymousIpList" }
    CoreRuleSet            = { name = "AWS-CoreRuleSet", priority = 40, group = "AWSManagedRulesCommonRuleSet" }
    SQLDatabaseRuleSet     = { name = "AWS-SQLDatabaseRuleSet", priority = 50, group = "AWSManagedRulesSQLiRuleSet" }
  }
}
