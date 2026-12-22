output "api_id" {
  description = "API Gateway REST API ID"
  value       = aws_api_gateway_rest_api.main.id
}

output "api_arn" {
  description = "API Gateway REST API ARN"
  value       = aws_api_gateway_rest_api.main.arn
}

output "api_execution_arn" {
  description = "API Gateway REST API execution ARN"
  value       = aws_api_gateway_rest_api.main.execution_arn
}

output "api_name" {
  description = "API Gateway REST API name"
  value       = aws_api_gateway_rest_api.main.name
}

output "root_resource_id" {
  description = "API Gateway root resource ID"
  value       = aws_api_gateway_rest_api.main.root_resource_id
}

output "stage_name" {
  description = "API Gateway stage name"
  value       = aws_api_gateway_stage.main.stage_name
}

output "stage_arn" {
  description = "API Gateway stage ARN"
  value       = aws_api_gateway_stage.main.arn
}

output "invoke_url" {
  description = "API Gateway stage invoke URL"
  value       = aws_api_gateway_stage.main.invoke_url
}

output "cloudwatch_log_group_name" {
  description = "CloudWatch log group name for API Gateway"
  value       = var.enable_cloudwatch_logging ? aws_cloudwatch_log_group.api_gateway[0].name : null
}

output "cloudwatch_log_group_arn" {
  description = "CloudWatch log group ARN for API Gateway"
  value       = var.enable_cloudwatch_logging ? aws_cloudwatch_log_group.api_gateway[0].arn : null
}

output "api_key_selection_expression" {
  description = "API key selection expression"
  value       = var.api_key_selection_expression
}

output "deployment_id" {
  description = "API Gateway deployment ID"
  value       = aws_api_gateway_deployment.main.id
}
