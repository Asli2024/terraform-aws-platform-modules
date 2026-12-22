variable "aws_region" {
  description = "AWS region containing the VPC."
  type        = string
  default     = "us-east-1"
}

variable "vpc_id" {
  description = "ID of the existing VPC for the security group."
  type        = string
}

variable "sg_name" {
  description = "Name of the security group."
  type        = string
  default     = "example-https"
}

variable "allowed_ingress_cidr" {
  description = "Trusted IPv4 CIDR permitted to connect on HTTPS."
  type        = string
}

variable "allowed_egress_cidr" {
  description = "Destination IPv4 CIDR permitted for outbound HTTPS."
  type        = string
}