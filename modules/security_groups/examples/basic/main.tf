module "security_group" {
  source = "../.."

  vpc_id         = var.vpc_id
  sg_name        = var.sg_name
  sg_description = "Allow HTTPS traffic from a trusted network"

  ingress_rules = [
    {
      description = "HTTPS from the trusted network"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = [var.allowed_ingress_cidr]
    }
  ]

  egress_rules = [
    {
      description = "HTTPS to the destination network"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = [var.allowed_egress_cidr]
    }
  ]
}
