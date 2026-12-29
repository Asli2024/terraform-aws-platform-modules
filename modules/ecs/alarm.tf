# Alarms for this service. Load balancer level and RDS alarms live elsewhere.

locals {
  # Blue/green swaps traffic between these, so both must be watched.
  # The for/if form makes this empty when alarms are disabled.
  alarm_target_groups = {
    for name, suffix in {
      primary     = local.primary_tg_suffix
      replacement = local.replacement_tg_suffix
    } : name => suffix if var.enable_alarms
  }

  alarm_ecs_utilization = {
    for name, cfg in {
      cpu    = { metric = "CPUUtilization", threshold = var.cpu_alarm_threshold, minutes = 15 }
      memory = { metric = "MemoryUtilization", threshold = var.memory_alarm_threshold, minutes = 5 }
    } : name => cfg if var.enable_alarms
  }
}

# ---------------------------------------------------------------------------
# ECS
# ---------------------------------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "ecs_utilization_high" {
  for_each = local.alarm_ecs_utilization

  alarm_name          = "${local.service_name_effective}-ecs-${each.key}-high"
  alarm_description   = "ECS ${each.key} above ${each.value.threshold}% for ${each.value.minutes} minutes"
  comparison_operator = "GreaterThanThreshold"
  threshold           = each.value.threshold
  evaluation_periods  = each.value.minutes
  period              = 60
  namespace           = "AWS/ECS"
  metric_name         = each.value.metric
  statistic           = "Average"
  alarm_actions       = var.alarm_actions
  ok_actions          = var.alarm_actions

  dimensions = {
    ClusterName = aws_ecs_cluster.this.name
    ServiceName = aws_ecs_service.this.name
  }
}

# Uses Container Insights, which main.tf enables on the cluster
resource "aws_cloudwatch_metric_alarm" "ecs_tasks_missing" {
  count = var.enable_alarms ? 1 : 0

  alarm_name          = "${local.service_name_effective}-ecs-tasks-below-desired"
  alarm_description   = "Fewer ECS tasks running than desired for 5 minutes"
  comparison_operator = "GreaterThanThreshold"
  threshold           = 0
  evaluation_periods  = 5
  treat_missing_data  = "breaching"
  alarm_actions       = var.alarm_actions
  ok_actions          = var.alarm_actions

  metric_query {
    id          = "missing"
    expression  = "desired - running"
    label       = "Missing tasks"
    return_data = true
  }

  dynamic "metric_query" {
    for_each = { desired = "DesiredTaskCount", running = "RunningTaskCount" }

    content {
      id = metric_query.key

      metric {
        namespace   = "ECS/ContainerInsights"
        metric_name = metric_query.value
        stat        = "Average"
        period      = 60

        dimensions = {
          ClusterName = aws_ecs_cluster.this.name
          ServiceName = aws_ecs_service.this.name
        }
      }
    }
  }
}

# ---------------------------------------------------------------------------
# Target groups
# ---------------------------------------------------------------------------

# Also stops and rolls back CodeDeploy deployments (see main.tf). Fires after
# 2 minutes so that it can act within the 5 minute canary window.
resource "aws_cloudwatch_metric_alarm" "target_5xx" {
  for_each = local.alarm_target_groups

  alarm_name          = "${local.service_name_effective}-target-5xx-${each.key}"
  alarm_description   = "Service is returning 5XX errors (${each.key} target group)"
  comparison_operator = "GreaterThanThreshold"
  threshold           = var.target_5xx_alarm_threshold
  evaluation_periods  = 2
  period              = 60
  namespace           = "AWS/ApplicationELB"
  metric_name         = "HTTPCode_Target_5XX_Count"
  statistic           = "Sum"
  treat_missing_data  = "notBreaching"
  alarm_actions       = var.alarm_actions
  ok_actions          = var.alarm_actions

  dimensions = {
    LoadBalancer = local.alb_suffix
    TargetGroup  = each.value
  }
}

resource "aws_cloudwatch_metric_alarm" "target_latency" {
  for_each = local.alarm_target_groups

  alarm_name          = "${local.service_name_effective}-target-latency-p95-${each.key}"
  alarm_description   = "p95 response time is high (${each.key} target group)"
  comparison_operator = "GreaterThanThreshold"
  threshold           = var.latency_alarm_threshold_seconds
  evaluation_periods  = 5
  period              = 60
  namespace           = "AWS/ApplicationELB"
  metric_name         = "TargetResponseTime"
  extended_statistic  = "p95"
  treat_missing_data  = "notBreaching"
  alarm_actions       = var.alarm_actions
  ok_actions          = var.alarm_actions

  dimensions = {
    LoadBalancer = local.alb_suffix
    TargetGroup  = each.value
  }
}

resource "aws_cloudwatch_metric_alarm" "target_unhealthy" {
  for_each = local.alarm_target_groups

  alarm_name          = "${local.service_name_effective}-target-unhealthy-${each.key}"
  alarm_description   = "One or more tasks failing health checks (${each.key} target group)"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  threshold           = 1
  evaluation_periods  = 5
  period              = 60
  namespace           = "AWS/ApplicationELB"
  metric_name         = "UnHealthyHostCount"
  statistic           = "Maximum"
  treat_missing_data  = "notBreaching"
  alarm_actions       = var.alarm_actions
  ok_actions          = var.alarm_actions

  dimensions = {
    LoadBalancer = local.alb_suffix
    TargetGroup  = each.value
  }
}

# ---------------------------------------------------------------------------
# Failed deployments
# ---------------------------------------------------------------------------

resource "aws_cloudwatch_event_rule" "deployment_failed" {
  count = var.enable_alarms ? 1 : 0

  name        = "${local.service_name_effective}-deployment-failed"
  description = "CodeDeploy deployment failed or was stopped"

  event_pattern = jsonencode({
    source        = ["aws.codedeploy"]
    "detail-type" = ["CodeDeploy Deployment State-change Notification"]
    detail = {
      state       = ["FAILURE", "STOP"]
      application = [aws_codedeploy_app.this.name]
    }
  })
}

# The SNS topic policy must allow events.amazonaws.com to publish
resource "aws_cloudwatch_event_target" "deployment_failed" {
  count = var.enable_alarms ? length(var.alarm_actions) : 0

  rule = aws_cloudwatch_event_rule.deployment_failed[0].name
  arn  = var.alarm_actions[count.index]
}
