locals {
  public_subnets = {
    for i, cidr in var.public_subnet_cidr_blocks :
    "public-${i}" => {
      cidr = cidr
      az   = data.aws_availability_zones.available.names[i]
    }
  }
  private_subnets = {
    for i, cidr in var.private_subnet_cidr_blocks :
    "private-${i}" => {
      cidr = cidr
      az   = data.aws_availability_zones.available.names[i]
    }
  }

  public_subnet_keys = keys(local.public_subnets)
  nat_gateway_subnet_key = var.nat_gateway_public_subnet_key != "" ? var.nat_gateway_public_subnet_key : (
    length(local.public_subnet_keys) > 0 ? local.public_subnet_keys[0] : null
  )

  flow_logs_enabled        = var.enable_vpc_flow_logs
  use_customer_managed_kms = var.vpc_flow_logs_encryption_mode == "CUSTOMER_MANAGED"
  create_flow_logs_kms_key = local.flow_logs_enabled && local.use_customer_managed_kms && trimspace(var.vpc_flow_logs_kms_key_arn) == ""
}
