module "rds" {
  source = "../.."

  identifier                 = var.identifier
  db_name                    = var.db_name
  vpc_id                     = var.vpc_id
  private_subnet_ids         = var.private_subnet_ids
  allowed_security_group_ids = var.allowed_security_group_ids

  engine_version = var.engine_version
  instance_class = var.instance_class
  multi_az       = var.multi_az

  deletion_protection = var.deletion_protection
  skip_final_snapshot = var.skip_final_snapshot
  alarm_actions       = var.alarm_actions
}