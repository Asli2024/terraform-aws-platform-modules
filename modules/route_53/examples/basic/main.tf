module "route_53" {
  source    = "../../"
  zone_name = var.domain_name

  alias_records = {
    test = {
      name            = var.domain_name
      target_dns_name = module.alb.dns_name
      target_zone_id  = module.alb.zone_id
    }
  }
}
