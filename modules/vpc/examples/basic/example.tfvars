project_name = "platform"
environment  = "dev"
region       = "eu-west-1"

common_tags = {
  Project     = "platform"
  Environment = "dev"
  ManagedBy   = "Terraform"
  Example     = "basic"
}

vpc_cidr_block             = "10.0.0.0/16"
public_subnet_cidr_blocks  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidr_blocks = ["10.0.11.0/24", "10.0.12.0/24"]

enable_nat_gateway            = false
nat_gateway_public_subnet_key = ""
enable_vpc_flow_logs          = true
vpc_flow_logs_encryption_mode = "AWS_MANAGED"
vpc_flow_log_role_name        = "platform-dev-vpc-flow-logs-role"
