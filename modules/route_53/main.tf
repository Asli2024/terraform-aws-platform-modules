resource "aws_route53_zone" "this" {
  name    = var.zone_name
  comment = var.comment
  tags    = var.tags
}

resource "aws_route53_record" "alias" {
  for_each = var.alias_records

  zone_id = aws_route53_zone.this.zone_id
  name    = each.value.name
  type    = "A"

  alias {
    name                   = each.value.target_dns_name
    zone_id                = each.value.target_zone_id
    evaluate_target_health = true
  }
}
