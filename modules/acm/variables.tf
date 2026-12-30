variable "domain_name" {
  description = "Domain the certificate is for"
  type        = string
}

variable "subject_alternative_names" {
  description = "Extra names to cover, all in the same hosted zone"
  type        = list(string)
  default     = []
}

variable "zone_id" {
  description = "Route 53 hosted zone that manages the domain"
  type        = string
}

variable "tags" {
  description = "Tags to apply to the certificate"
  type        = map(string)
  default     = {}
}
