output "arn" {
  description = "ARN of the internet-facing ALB."
  value       = aws_lb.this.arn
}

output "dns_name" {
  description = "DNS name of the ALB."
  value       = aws_lb.this.dns_name
}

output "zone_id" {
  description = "Canonical hosted zone ID for Route 53 alias records."
  value       = aws_lb.this.zone_id
}

output "production_listener_arn" {
  description = "ARN of the HTTPS production listener."
  value       = var.create_blue_green_target_groups ? aws_lb_listener.https_codedeploy[0].arn : aws_lb_listener.https_external[0].arn
}

output "target_group_arn" {
  description = "Initial target group ARN."
  value       = var.create_blue_green_target_groups ? aws_lb_target_group.blue[0].arn : var.existing_target_group_arn
}

output "replacement_target_group_arn" {
  description = "Replacement target group ARN when blue/green mode is enabled."
  value       = var.create_blue_green_target_groups ? aws_lb_target_group.green[0].arn : null
}

output "blue_target_group_arn" {
  value      = try(aws_lb_target_group.blue[0].arn, null)
  depends_on = [aws_lb_listener.https_codedeploy]
}

output "green_target_group_arn" {
  value      = try(aws_lb_target_group.green[0].arn, null)
  depends_on = [aws_lb_listener.https_codedeploy]
}
