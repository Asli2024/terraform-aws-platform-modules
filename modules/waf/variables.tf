variable "scope" {
  description = "REGIONAL for load balancers, CLOUDFRONT for CloudFront"
  type        = string
  default     = "CLOUDFRONT"

  validation {
    condition     = contains(["CLOUDFRONT", "REGIONAL"], var.scope)
    error_message = "scope must be CLOUDFRONT or REGIONAL."
  }
}

variable "count_only" {
  description = "Log matching requests without blocking them"
  type        = bool
  default     = false
}
