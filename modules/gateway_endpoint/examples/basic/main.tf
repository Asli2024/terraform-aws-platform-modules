module "gateway_endpoint" {
  source          = "../../"
  service_names   = var.interface_endpoints
  vpc_id          = var.vpc_id
  route_table_ids = var.route_table_ids
  name_prefix     = "vpce"
  common_tags     = var.common_tags
  region          = var.region
}
