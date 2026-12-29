# ---------- Network: private, reachable only from allowed security groups ----------

resource "aws_db_subnet_group" "this" {
  name       = var.identifier
  subnet_ids = var.private_subnet_ids
  tags       = var.tags
}

resource "aws_security_group" "this" {
  name_prefix = "${var.identifier}-rds-"
  description = "PostgreSQL access for ${var.identifier}"
  vpc_id      = var.vpc_id
  tags        = merge(var.tags, { Name = "${var.identifier}-rds" })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "postgres" {
  count = length(var.allowed_security_group_ids)

  security_group_id            = aws_security_group.this.id
  referenced_security_group_id = var.allowed_security_group_ids[count.index]
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  description                  = "PostgreSQL from an allowed security group"
}

# ---------- Settings and logs ----------

resource "aws_db_parameter_group" "this" {
  name_prefix = "${var.identifier}-"
  family      = "postgres${local.engine_major}"
  tags        = var.tags

  # Only accept encrypted connections
  parameter {
    name  = "rds.force_ssl"
    value = "1"
  }

  # Log queries that take longer than 1 second
  parameter {
    name  = "log_min_duration_statement"
    value = "1000"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Created here so that retention is set, otherwise RDS keeps logs forever
resource "aws_cloudwatch_log_group" "this" {
  for_each = local.log_exports

  name              = "/aws/rds/instance/${var.identifier}/${each.value}"
  retention_in_days = var.log_retention_days
  tags              = var.tags
}

# ---------- Database ----------

resource "aws_db_instance" "this" {
  identifier     = var.identifier
  engine         = "postgres"
  engine_version = var.engine_version
  instance_class = var.instance_class

  # Storage grows automatically up to the maximum
  storage_type          = "gp3"
  allocated_storage     = var.allocated_storage_gb
  max_allocated_storage = var.max_allocated_storage_gb
  storage_encrypted     = true
  kms_key_id            = var.kms_key_arn

  # RDS creates the password and stores it in Secrets Manager
  db_name                             = var.db_name
  username                            = var.main_username
  manage_master_user_password         = true
  iam_database_authentication_enabled = true

  multi_az               = var.multi_az
  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.this.id]
  publicly_accessible    = false
  port                   = 5432

  backup_retention_period = var.backup_retention_days
  backup_window           = "02:00-03:00"
  copy_tags_to_snapshot   = true

  maintenance_window         = "sun:03:30-sun:04:30"
  auto_minor_version_upgrade = true
  apply_immediately          = var.apply_immediately

  deletion_protection       = var.deletion_protection
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : "${var.identifier}-final"

  parameter_group_name                  = aws_db_parameter_group.this.name
  enabled_cloudwatch_logs_exports       = local.log_exports
  performance_insights_enabled          = true
  performance_insights_retention_period = 7

  tags = var.tags

  lifecycle {
    precondition {
      condition     = var.max_allocated_storage_gb > var.allocated_storage_gb
      error_message = "max_allocated_storage_gb must be larger than allocated_storage_gb."
    }
  }

  depends_on = [aws_cloudwatch_log_group.this]
}
