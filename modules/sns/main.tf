resource "aws_sns_topic" "this" {
  name                             = local.topic_name
  display_name                     = var.display_name != "" ? var.display_name : null
  fifo_topic                       = local.resolved_topic_type == "FIFO" ? true : false
  content_based_deduplication      = var.enable_content_based_deduplication && local.resolved_topic_type == "FIFO" ? true : false
  kms_master_key_id                = var.kms_key_arn
  http_success_feedback_role_arn   = try(aws_iam_role.topic_feedback[0].arn, null)
  http_failure_feedback_role_arn   = try(aws_iam_role.topic_feedback[0].arn, null)
  sqs_success_feedback_role_arn    = try(aws_iam_role.topic_feedback[0].arn, null)
  sqs_failure_feedback_role_arn    = try(aws_iam_role.topic_feedback[0].arn, null)
  lambda_success_feedback_role_arn = try(aws_iam_role.topic_feedback[0].arn, null)
  lambda_failure_feedback_role_arn = try(aws_iam_role.topic_feedback[0].arn, null)

  tags = local.common_tags
}

resource "aws_sns_topic_policy" "this" {
  count  = var.access_policy != null ? 1 : 0
  arn    = aws_sns_topic.this.arn
  policy = var.access_policy
}

resource "aws_sns_topic_policy" "delivery_policy" {
  count  = var.delivery_policy != null ? 1 : 0
  arn    = aws_sns_topic.this.arn
  policy = var.delivery_policy
}

resource "aws_sns_topic_subscription" "this" {
  for_each = {
    for idx, sub in var.subscriptions : idx => sub
  }

  topic_arn              = aws_sns_topic.this.arn
  protocol               = each.value.protocol
  endpoint               = each.value.endpoint
  endpoint_auto_confirms = each.value.endpoint_auto_confirms
  raw_message_delivery   = each.value.raw_message_delivery
  filter_policy          = each.value.filter_policy

  depends_on = [aws_sns_topic.this]
}

# IAM role for delivery status feedback
resource "aws_iam_role" "topic_feedback" {
  count = length(var.subscriptions) > 0 ? 1 : 0

  name = "${local.topic_name}-feedback-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "sns.amazonaws.com"
      }
    }]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy" "topic_feedback" {
  count = length(var.subscriptions) > 0 ? 1 : 0

  name = "${local.topic_name}-feedback-policy"
  role = aws_iam_role.topic_feedback[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}
