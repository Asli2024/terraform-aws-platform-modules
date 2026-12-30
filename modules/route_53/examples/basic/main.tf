module "route_53" {
  source    = "../../"
  zone_name = var.domain_name
}
