output "nat_gateway_id" {
  description = "ID of the NAT Gateway when enabled"
  value       = var.enable_nat_gateway ? aws_nat_gateway.main[0].id : null
}

output "nat_gateway_eip_id" {
  description = "Allocation ID of the NAT Gateway Elastic IP when enabled"
  value       = var.enable_nat_gateway ? aws_eip.nat_gateway[0].id : null
}

output "nat_gateway_eip_public_ip" {
  description = "Public IP address of the NAT Gateway Elastic IP when enabled"
  value       = var.enable_nat_gateway ? aws_eip.nat_gateway[0].public_ip : null
}
