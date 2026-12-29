module "interface_endpoint" {
  source = "../../"

  service_names       = ["com.amazonaws.us-east-1.s3"]
  vpc_id              = "vpc-12345678"
  subnet_ids          = ["subnet-12345678", "subnet-87654321"]
  security_group_ids  = ["sg-12345678"]
  private_dns_enabled = true
  ip_address_type     = "ipv4"
  attach_policy       = true
  name_prefix         = "vpce"
  environment         = "dev"
}
