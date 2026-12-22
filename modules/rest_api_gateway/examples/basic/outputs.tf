output "api_id" {
  description = "API Gateway ID"
  value       = module.rest_api_gateway.api_id
}

output "api_name" {
  description = "API Gateway Name"
  value       = module.rest_api_gateway.api_name
}

output "invoke_url" {
  description = "API Gateway Invoke URL"
  value       = module.rest_api_gateway.invoke_url
}

output "hello_endpoint" {
  description = "URL to call the hello endpoint"
  value       = "${module.rest_api_gateway.invoke_url}/hello"
}

output "stage_name" {
  description = "API Stage Name"
  value       = module.rest_api_gateway.stage_name
}

output "cloudwatch_log_group" {
  description = "CloudWatch Log Group Name"
  value       = module.rest_api_gateway.cloudwatch_log_group_name
}

output "lambda_function_name" {
  description = "Lambda Function Name"
  value       = aws_lambda_function.hello_world.function_name
}

output "lambda_function_arn" {
  description = "Lambda Function ARN"
  value       = aws_lambda_function.hello_world.arn
}

