output "dns_name" {
  value = module.alb.dns_name
}

output "arn" {
  value = module.alb.arn
}

output "zone_id" {
  value = module.alb.zone_id
}

output "production_listener_arn" {
  value = module.alb.production_listener_arn
}

output "target_group_arn" {
  value = module.alb.target_group_arn
}

output "replacement_target_group_arn" {
  value = module.alb.replacement_target_group_arn
}

output "blue_target_group_arn" {
  value = module.alb.blue_target_group_arn
}

output "green_target_group_arn" {
  value = module.alb.green_target_group_arn
}
