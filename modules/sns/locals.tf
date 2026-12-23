locals {
  resolved_topic_type = var.fifo_topic != null ? (var.fifo_topic ? "FIFO" : "Standard") : var.topic_type

  topic_name = var.topic_name_override != null ? var.topic_name_override : (
    local.resolved_topic_type == "FIFO" ?
    "${var.project_name}-${var.topic_name_suffix}-${var.environment}.fifo" :
    "${var.project_name}-${var.topic_name_suffix}-${var.environment}"
  )

  common_tags = merge(var.tags, {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
}
