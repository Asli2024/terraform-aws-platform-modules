locals {
  service_name_effective = coalesce(var.service_name, var.family)

  primary_tg_suffix     = split(":", var.target_group_arn)[5]
  replacement_tg_suffix = split(":", var.replacement_target_group_arn)[5]
  primary_tg_name       = split("/", local.primary_tg_suffix)[1]
  replacement_tg_name   = split("/", local.replacement_tg_suffix)[1]
  alb_suffix            = join("/", slice(split("/", var.production_listener_arn), 1, 4))
}
