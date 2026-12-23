module "dynamodb" {
  source = "../../"

  table_name              = var.table_name
  hash_key                = var.hash_key
  deletion_window_in_days = var.deletion_window_in_days
}
