output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main_vpc.id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main_vpc.cidr_block
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = [for subnet in aws_subnet.public_subnet : subnet.id]
}

output "public_subnet_map" {
  description = "Map of public subnet names to IDs"
  value       = { for key, subnet in aws_subnet.public_subnet : key => subnet.id }
}

output "private_subnet_ids" {
  description = "List of private subnet IDs"
  value       = [for subnet in aws_subnet.private_subnet : subnet.id]
}

output "private_subnet_map" {
  description = "Map of private subnet names to IDs"
  value       = { for key, subnet in aws_subnet.private_subnet : key => subnet.id }
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.IGW.id
}

output "public_route_table_id" {
  description = "ID of the public route table"
  value       = aws_route_table.public_rt.id
}

output "private_route_table_id" {
  description = "ID of the private route table"
  value       = aws_route_table.private_rt.id
}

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

