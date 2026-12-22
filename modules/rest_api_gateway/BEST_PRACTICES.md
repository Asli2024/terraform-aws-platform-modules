# REST API Gateway Module - Best Practices Guide

This document outlines the best practices implemented in this module and how to use them effectively.

## 1. Security Best Practices

### IAM Least Privilege
```hcl
# ✓ GOOD: Minimal permissions
resource "aws_iam_role_policy" "api_gateway_cloudwatch" {
  policy = jsonencode({
    Statement = [{
      Action = [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ]
      Effect   = "Allow"
      Resource = "*"
    }]
  })
}
```

### API Key Management
```hcl
# ✓ GOOD: API key required for sensitive endpoints
lambda_integration_configs = {
  admin_api = {
    function_arn     = aws_lambda_function.admin.arn
    function_name    = aws_lambda_function.admin.function_name
    http_method      = "POST"
    resource_path    = "admin"
    api_key_required = true  # Enforce API key
  }
}
```

### Resource-based Policies
```hcl
# ✓ GOOD: Environment-specific policies
# Production API is publicly accessible
# Development API can be restricted
```

## 2. Logging Best Practices

### Structured Logging Format
```hcl
# ✓ GOOD: JSON structured logs for easy parsing
access_log_setting {
  format = jsonencode({
    requestId          = "$context.requestId"
    httpMethod         = "$context.httpMethod"
    resourcePath       = "$context.resourcePath"
    status             = "$context.status"
    integrationLatency = "$context.integration.latency"
    error              = "$context.error.message"
  })
}
```

### Log Retention
```hcl
# ✓ GOOD: Set appropriate retention based on environment
log_retention_days = var.environment == "prod" ? 90 : 30
```

### CloudWatch Alarms
```hcl
# ✓ GOOD: Monitor 5XX errors and throttling
resource "aws_cloudwatch_metric_alarm" "api_errors" {
  metric_name         = "5XXError"
  threshold           = "10"
  alarm_description   = "Alert when API Gateway 5XX errors exceed threshold"
  treat_missing_data  = "notBreaching"
}
```

## 3. Performance Best Practices

### Throttling Configuration
```hcl
# ✓ GOOD: Set realistic throttling limits
throttling_burst_limit = 5000   # Spikes
throttling_rate_limit  = 10000  # Sustained

# ✓ GOOD: Monitor throttling events
resource "aws_cloudwatch_metric_alarm" "throttling" {
  metric_name       = "Count"
  threshold         = "100"
  alarm_description = "Alert when API throttling occurs"
}
```

### Caching Strategy
```hcl
# ✓ GOOD: Disable caching by default for safety
settings = {
  "cache_cluster_enabled" = false
}

# If enabling cache:
# - Use only for GET requests
# - Set appropriate TTL
# - Monitor cache hit ratio
```

### Regional Endpoints
```hcl
# ✓ GOOD: Use REGIONAL endpoints for lower latency
endpoint_configuration {
  types = ["REGIONAL"]
}

# EDGE should only be used for global distribution
# PRIVATE requires VPC integration
```

## 4. Monitoring Best Practices

### Enable Detailed Metrics
```hcl
# ✓ GOOD: Enable all metrics for observability
enable_metrics = true

settings = {
  "metrics/enabled" = true
}
```

### X-Ray Tracing
```hcl
# ✓ GOOD: Enable X-Ray in production for debugging
enable_xray_tracing = var.environment == "prod" ? true : false
```

### Key Metrics to Monitor
1. **4XXError** - Client errors (incorrect requests)
2. **5XXError** - Server errors (backend issues)
3. **Latency** - API response time
4. **Count** - Total requests
5. **CacheHitCount** - Cache effectiveness
6. **CacheMissCount** - Cache misses
7. **ThrottledCount** - Rate limit violations

## 5. API Design Best Practices

### CORS Configuration
```hcl
# ✓ GOOD: Explicit CORS origins in production
enable_cors           = true
cors_allowed_origins  = ["https://app.example.com"]
cors_allowed_methods  = ["GET", "POST", "PUT", "DELETE"]
cors_allowed_headers  = ["Content-Type", "Authorization"]
cors_max_age         = 3600

# ✗ AVOID: Wildcard origins in production
cors_allowed_origins = ["*"]
```

### Resource Design
```hcl
# ✓ GOOD: Hierarchical, RESTful resource paths
lambda_integration_configs = {
  get_users = {
    resource_path = "users"
    http_method   = "GET"
  }
  get_user = {
    resource_path = "users/{id}"  # Hierarchy
    http_method   = "GET"
  }
  create_user = {
    resource_path = "users"
    http_method   = "POST"
  }
}
```

### Request Validation
```hcl
# ✓ GOOD: Enable validation for data quality
enable_request_validation = true

# Lambda handler should also validate:
# - Input schema
# - Required fields
# - Data types
# - Business logic constraints
```

## 6. Deployment Best Practices

### Environment Separation
```hcl
# ✓ GOOD: Deploy separate instances per environment
module "api_gateway_dev" {
  source = "../modules/rest_api_gateway"
  environment = "dev"
  # Different settings per environment
}

module "api_gateway_prod" {
  source = "../modules/rest_api_gateway"
  environment = "prod"
  # Different settings per environment
}
```

### Automatic Redeployment
```hcl
# ✓ GOOD: SHA1 triggers detect configuration changes
triggers = {
  redeployment = sha1(jsonencode([
    aws_api_gateway_resource.proxy,
    aws_api_gateway_method.proxy,
    aws_api_gateway_integration.lambda,
  ]))
}
```

### Staging Strategy
```hcl
# ✓ GOOD: Use stage names for versioning
stage_name = "v1"
# Allows running multiple API versions simultaneously
# API URL: https://{api-id}.execute-api.{region}.amazonaws.com/v1
```

## 7. Cost Optimization

### Monitor API Usage
```hcl
# ✓ GOOD: Enable metrics to understand usage patterns
enable_metrics = true

# Monitor:
# - Request count trends
# - Throttling events
# - 4XX vs 5XX error ratios
# - Integration latency
```

### Right-size Throttling
```hcl
# ✓ GOOD: Set throttling based on actual needs
throttling_burst_limit = 1000   # Adjust based on actual traffic
throttling_rate_limit  = 2000   # Avoid over-provisioning

# Monitor for throttling events:
# - If frequent: increase limits
# - If none: decrease limits to save costs
```

### Cache Efficiency
```hcl
# ✓ GOOD: Monitor cache effectiveness
# CacheHitCount and CacheMissCount should show:
# - High hit ratio = good cache strategy
# - Low hit ratio = reconsider caching
```

## 8. Disaster Recovery

### Backup Strategy
```hcl
# ✓ GOOD: Version API in Git
# Terraform files should be in version control
# Document all API changes

# ✓ GOOD: Use stage names for rollback
# Keep previous versions available
# Can quickly rollback by updating stage_name
```

### High Availability
```hcl
# ✓ GOOD: AWS API Gateway is multi-AZ
# No additional configuration needed
# Lambda backends should also be multi-AZ

# ✗ AVOID: Single Lambda in one AZ
# ✓ GOOD: Use multiple Lambda regions or concurrency
```

## 9. Compliance & Audit

### Tagging Strategy
```hcl
# ✓ GOOD: Comprehensive tags for compliance
tags = {
  Environment = "prod"
  Project     = "PaymentAPI"
  CostCenter  = "Engineering"
  Compliance  = "PCI-DSS"
  DataClass   = "Confidential"
  Owner       = "TeamA"
}
```

### Logging for Audit
```hcl
# ✓ GOOD: Enable logging for all APIs
enable_cloudwatch_logging = true
log_retention_days       = 90  # Minimum for compliance

# ✓ GOOD: Include all relevant context
access_log_setting {
  format = jsonencode({
    requestId   = "$context.requestId"
    principal   = "$context.identity.cognitoIdentityId"
    source_ip   = "$context.identity.sourceIp"
    requestTime = "$context.requestTime"
    # ... more fields
  })
}
```

### Data Protection
```hcl
# ✓ GOOD: Don't log sensitive data by default
"data_trace_enabled" = var.environment == "dev" ? true : false

# ✓ GOOD: Use encryption in transit
# API Gateway enforces HTTPS
```

## 10. Troubleshooting Best Practices

### Enable Debug Logging
```hcl
# ✓ GOOD: Dev environment has full logging
"logging/loglevel"                   = "INFO"
"logging/dataFullyCloudWatchLogsEnabled" = true
"data_trace_enabled"                 = true
```

### Check CloudWatch Metrics
```bash
# ✓ GOOD: Monitor these metrics for issues
aws cloudwatch get-metric-statistics \
  --namespace AWS/ApiGateway \
  --metric-name 5XXError \
  --start-time 2024-01-01T00:00:00Z \
  --end-time 2024-01-02T00:00:00Z \
  --period 3600 \
  --statistics Sum
```

### Validate Lambda Integration
```hcl
# ✓ GOOD: Check Lambda permissions
aws lambda get-policy --function-name my-function

# ✓ GOOD: Test API endpoint
curl https://{api-id}.execute-api.{region}.amazonaws.com/prod/endpoint
```

## Common Pitfalls to Avoid

### ✗ Avoid
```hcl
# Don't use EDGE endpoints unless you need global distribution
endpoint_configuration {
  types = ["EDGE"]
}

# Don't enable caching for all methods
cache_cluster_enabled = true

# Don't use wildcard CORS in production
cors_allowed_origins = ["*"]

# Don't log sensitive data in production
data_trace_enabled = true
```

### ✓ Do
```hcl
# Use REGIONAL by default
endpoint_configuration {
  types = ["REGIONAL"]
}

# Enable caching selectively
# Only cache GET requests with appropriate TTL

# Restrict CORS to known origins
cors_allowed_origins = ["https://app.example.com"]

# Disable data tracing in production
data_trace_enabled = var.environment == "dev" ? true : false
```

## Summary Checklist

Before deploying to production:

- [ ] Enable CloudWatch logging
- [ ] Set appropriate log retention
- [ ] Configure throttling limits
- [ ] Set up CloudWatch alarms
- [ ] Restrict CORS origins
- [ ] Validate API keys for sensitive endpoints
- [ ] Enable X-Ray tracing for debugging
- [ ] Configure IAM roles with minimal permissions
- [ ] Tag all resources appropriately
- [ ] Disable data tracing in production
- [ ] Test API endpoints
- [ ] Monitor metrics for 24+ hours
- [ ] Document API endpoints and usage
- [ ] Set up incident response procedures
