locals {
  endpoint_name_map = {
    for s in var.service_names : s => replace(replace(replace(s, "com.amazonaws.", ""), ".amazonaws.com", ""), ".", "-")
  }
}
