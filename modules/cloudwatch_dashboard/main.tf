# ---------- SNS: one topic for all alarm emails ----------

resource "aws_sns_topic" "cloudwatch_alarms" {
  name = "${var.environment}-cloudwatch-alarms"

  tags = {
    Purpose = "CloudWatch alarms"
  }
}

resource "aws_sns_topic_subscription" "alarm_email" {
  for_each = toset(var.alarm_email)

  topic_arn = aws_sns_topic.cloudwatch_alarms.arn
  protocol  = "email"
  endpoint  = each.value
}

resource "aws_sns_topic_policy" "alarms" {
  arn = aws_sns_topic.cloudwatch_alarms.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = [
          "cloudwatch.amazonaws.com",
          "events.amazonaws.com",
          "events.rds.amazonaws.com",
        ]
      }
      Action   = "sns:Publish"
      Resource = aws_sns_topic.cloudwatch_alarms.arn
    }]
  })
}

# ---------- Dashboard ----------

locals {
  # Repeated parts of each metric
  ecs = ["ClusterName", var.cluster_name, "ServiceName", var.service_name]
  alb = ["LoadBalancer", var.alb_arn_suffix]
  rds = ["DBInstanceIdentifier", var.rds_instance_identifier]

  # Turns each target group ARN into: targetgroup/<name>/<id>
  target_groups = { for name, arn in var.target_group_arns : name => split(":", arn)[5] }

  sections = [
    {
      name = "ECS service"
      show = true
      graphs = [
        {
          title = "ECS CPU (%)", stat = "Average", max = 100
          metrics = [
            concat(["AWS/ECS", "CPUUtilization"], local.ecs, [{ label = "Average" }]),
            concat(["AWS/ECS", "CPUUtilization"], local.ecs, [{ label = "Maximum", stat = "Maximum" }]),
          ]
        },
        {
          title = "ECS memory (%)", stat = "Average", max = 100
          metrics = [
            concat(["AWS/ECS", "MemoryUtilization"], local.ecs, [{ label = "Average" }]),
            concat(["AWS/ECS", "MemoryUtilization"], local.ecs, [{ label = "Maximum", stat = "Maximum" }]),
          ]
        },
        {
          title = "ECS tasks", stat = "Average", max = null
          metrics = [
            concat(["ECS/ContainerInsights", "RunningTaskCount"], local.ecs, [{ label = "Running" }]),
            concat(["ECS/ContainerInsights", "DesiredTaskCount"], local.ecs, [{ label = "Desired" }]),
            concat(["ECS/ContainerInsights", "PendingTaskCount"], local.ecs, [{ label = "Pending" }]),
          ]
        },
      ]
    },
    {
      name = "Load balancer"
      show = true
      graphs = [
        {
          title = "Requests per minute", stat = "Sum", max = null
          metrics = [
            concat(["AWS/ApplicationELB", "RequestCount"], local.alb, [{ label = "Requests" }]),
          ]
        },
        {
          title = "5XX errors", stat = "Sum", max = null
          metrics = concat(
            [concat(["AWS/ApplicationELB", "HTTPCode_ELB_5XX_Count"], local.alb, [{ label = "Load balancer" }])],
            [for name, tg in local.target_groups :
              concat(["AWS/ApplicationELB", "HTTPCode_Target_5XX_Count", "TargetGroup", tg], local.alb, [{ label = "App (${name})" }])
            ],
          )
        },
        {
          title = "4XX errors", stat = "Sum", max = null
          metrics = [
            concat(["AWS/ApplicationELB", "HTTPCode_Target_4XX_Count"], local.alb, [{ label = "App" }]),
            concat(["AWS/ApplicationELB", "HTTPCode_ELB_4XX_Count"], local.alb, [{ label = "Load balancer" }]),
          ]
        },
        {
          title = "Response time p95 (seconds)", stat = "p95", max = null
          metrics = [for name, tg in local.target_groups :
            concat(["AWS/ApplicationELB", "TargetResponseTime", "TargetGroup", tg], local.alb, [{ label = name }])
          ]
        },
        {
          title = "Healthy targets", stat = "Minimum", max = null
          metrics = [for name, tg in local.target_groups :
            concat(["AWS/ApplicationELB", "HealthyHostCount", "TargetGroup", tg], local.alb, [{ label = name }])
          ]
        },
        {
          title = "Unhealthy targets", stat = "Maximum", max = null
          metrics = [for name, tg in local.target_groups :
            concat(["AWS/ApplicationELB", "UnHealthyHostCount", "TargetGroup", tg], local.alb, [{ label = name }])
          ]
        },
      ]
    },
    {
      name = "Database"
      show = var.rds_instance_identifier != null
      graphs = [
        {
          title = "RDS CPU (%)", stat = "Average", max = 100
          metrics = [
            concat(["AWS/RDS", "CPUUtilization"], local.rds, [{ label = "CPU" }]),
          ]
        },
        {
          title = "RDS connections", stat = "Average", max = null
          metrics = [
            concat(["AWS/RDS", "DatabaseConnections"], local.rds, [{ label = "Connections" }]),
          ]
        },
        {
          title = "RDS disk latency (seconds)", stat = "Average", max = null
          metrics = [
            concat(["AWS/RDS", "ReadLatency"], local.rds, [{ label = "Read" }]),
            concat(["AWS/RDS", "WriteLatency"], local.rds, [{ label = "Write" }]),
          ]
        },
        {
          title = "RDS free storage (GB)", stat = "Average", max = null
          metrics = [
            [{ expression = "storage / 1073741824", label = "Free storage", id = "storage_gb" }],
            concat(["AWS/RDS", "FreeStorageSpace"], local.rds, [{ id = "storage", visible = false }]),
          ]
        },
        {
          title = "RDS free memory (MB)", stat = "Average", max = null
          metrics = [
            [{ expression = "memory / 1048576", label = "Free memory", id = "memory_mb" }],
            concat(["AWS/RDS", "FreeableMemory"], local.rds, [{ id = "memory", visible = false }]),
          ]
        },
      ]
    },
  ]
}

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = var.dashboard_name

  dashboard_body = jsonencode({
    widgets = flatten([
      for section in local.sections : concat(
        [{
          type       = "text"
          width      = 24
          height     = 1
          properties = { markdown = "## ${section.name}" }
        }],
        [for graph in section.graphs : {
          type   = "metric"
          width  = 8
          height = 6
          properties = {
            title   = graph.title
            region  = var.region
            stat    = graph.stat
            period  = 60
            metrics = graph.metrics
            yAxis   = { left = { for k, v in { min = 0, max = graph.max } : k => v if v != null } }
          }
        }],
      ) if section.show
    ])
  })
}
