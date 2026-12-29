locals {
  rds_alarms = {
    for name, cfg in {
      cpu-high = {
        metric      = "CPUUtilization"
        operator    = "GreaterThanThreshold"
        threshold   = var.cpu_alarm_threshold
        minutes     = 15
        description = "Database CPU is high"
      }
      free-storage-low = {
        metric      = "FreeStorageSpace"
        operator    = "LessThanThreshold"
        threshold   = var.free_storage_alarm_gb * 1024 * 1024 * 1024
        minutes     = 15
        description = "Database is running out of disk space"
      }
      free-memory-low = {
        metric      = "FreeableMemory"
        operator    = "LessThanThreshold"
        threshold   = var.free_memory_alarm_mb * 1024 * 1024
        minutes     = 15
        description = "Database is running out of memory"
      }
      connections-high = {
        metric      = "DatabaseConnections"
        operator    = "GreaterThanThreshold"
        threshold   = var.connections_alarm_threshold
        minutes     = 5
        description = "Database is close to its connection limit"
      }
      read-latency-high = {
        metric      = "ReadLatency"
        operator    = "GreaterThanThreshold"
        threshold   = var.latency_alarm_ms / 1000
        minutes     = 10
        description = "Disk reads are slow"
      }
      write-latency-high = {
        metric      = "WriteLatency"
        operator    = "GreaterThanThreshold"
        threshold   = var.latency_alarm_ms / 1000
        minutes     = 10
        description = "Disk writes are slow"
      }
    } : name => cfg if var.enable_alarms
  }
}

resource "aws_cloudwatch_metric_alarm" "rds" {
  for_each = local.rds_alarms

  alarm_name          = "${var.identifier}-rds-${each.key}"
  alarm_description   = each.value.description
  comparison_operator = each.value.operator
  threshold           = each.value.threshold
  evaluation_periods  = each.value.minutes
  period              = 60
  namespace           = "AWS/RDS"
  metric_name         = each.value.metric
  statistic           = "Average"
  alarm_actions       = var.alarm_actions
  ok_actions          = var.alarm_actions
  tags                = var.tags

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.this.identifier
  }
}

# Failovers, failures and restarts are events, not metrics.
# The SNS topic policy must allow events.rds.amazonaws.com to publish.
resource "aws_db_event_subscription" "this" {
  count = var.enable_alarms ? length(var.alarm_actions) : 0

  name             = "${var.identifier}-events-${count.index}"
  sns_topic        = var.alarm_actions[count.index]
  source_type      = "db-instance"
  source_ids       = [aws_db_instance.this.identifier]
  event_categories = ["availability", "failover", "failure", "low storage"]
  tags             = var.tags
}
