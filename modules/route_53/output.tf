output "zone_id" {
  description = "ID of the hosted zone, needed by the ACM module"
  value       = aws_route53_zone.this.zone_id
}

output "name_servers" {
  description = "Add these as NS records wherever the parent domain is managed"
  value       = aws_route53_zone.this.name_servers
}
