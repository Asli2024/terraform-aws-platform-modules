output "name_servers" {
  description = "Add these as NS records in Cloudflare"
  value       = module.route_53.name_servers
}

output "zone_id" {
  description = "ID of the hosted zone, needed by the ACM module"
  value       = module.route_53.zone_id
}
