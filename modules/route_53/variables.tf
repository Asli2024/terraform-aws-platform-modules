variable "zone_name" {
  description = "Domain or subdomain that Route 53 will manage"
  type        = string
}

variable "comment" {
  description = "Comment shown on the hosted zone"
  type        = string
  default     = "Managed by Terraform"
}

variable "alias_records" {
  description = "Names to point at AWS load balancers or CloudFront"
  type = map(object({
    name            = string
    target_dns_name = string
    target_zone_id  = string
  }))
  default = {}
}

variable "tags" {
  description = "Tags to apply to the hosted zone"
  type        = map(string)
  default     = {}
}
