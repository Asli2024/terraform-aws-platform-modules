module "vpc" {
  source = "../.."

  vpc_cidr_block             = var.vpc_cidr_block
  public_subnet_cidr_blocks  = var.public_subnet_cidr_blocks
  private_subnet_cidr_blocks = var.private_subnet_cidr_blocks

  name_prefix = "${var.project_name}-${var.environment}"
  environment = var.environment

  enable_nat_gateway            = var.enable_nat_gateway
  nat_gateway_public_subnet_key = var.nat_gateway_public_subnet_key
  enable_vpc_flow_logs          = var.enable_vpc_flow_logs
  vpc_flow_logs_encryption_mode = var.vpc_flow_logs_encryption_mode
  vpc_flow_log_role_name        = var.vpc_flow_log_role_name
}
