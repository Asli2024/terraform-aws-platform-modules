locals {
  create_dynamodb_kms_key = var.enable_kms_encryption && var.kms_key_arn == null
  dynamodb_kms_key_arn    = var.enable_kms_encryption ? (var.kms_key_arn != null ? var.kms_key_arn : aws_kms_key.dynamodb[0].arn) : null
}

resource "aws_kms_key" "dynamodb" {
  count = local.create_dynamodb_kms_key ? 1 : 0

  description             = "KMS key for DynamoDB - ${var.table_name}"
  deletion_window_in_days = var.deletion_window_in_days
  enable_key_rotation     = true

  tags = {
    Name = "${var.table_name}-dynamodb-key"
  }
}

data "aws_iam_policy_document" "dynamodb_kms_policy" {
  count = local.create_dynamodb_kms_key ? 1 : 0

  statement {
    sid    = "EnableRootPermissions"
    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
    actions   = ["kms:*"]
    resources = ["*"]
  }

  statement {
    sid    = "AllowDynamoDBUseOfKey"
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["dynamodb.amazonaws.com"]
    }
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:CreateGrant",
      "kms:DescribeKey"
    ]
    resources = ["*"]
  }
}

resource "aws_kms_key_policy" "dynamodb_policy" {
  count = local.create_dynamodb_kms_key ? 1 : 0

  key_id = aws_kms_key.dynamodb[0].id
  policy = data.aws_iam_policy_document.dynamodb_kms_policy[0].json
}

resource "aws_dynamodb_table" "dictionary_words" {
  name         = var.table_name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = var.hash_key

  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  point_in_time_recovery {
    enabled = true
  }

  dynamic "server_side_encryption" {
    for_each = var.enable_kms_encryption ? [1] : []

    content {
      enabled     = true
      kms_key_arn = local.dynamodb_kms_key_arn
    }
  }

  attribute {
    name = var.hash_key
    type = "S"
  }

  ttl {
    attribute_name = "expiration_time"
    enabled        = true
  }

  tags = {
    Name = var.table_name
  }
}
