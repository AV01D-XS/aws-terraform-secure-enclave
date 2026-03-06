variable "aws_region" {
  description = "The AWS region to deploy the secure enclave"
  type        = string
  default     = "eu-central-1" # Frankfurt (Common for MENA compliance)
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "corporate_vpn_ip" {
  description = "The static IP address of the corporate VPN to allow SSH access (Zero Trust)"
  type        = string
  default     = "203.0.113.50/32" # Example placeholder IP
}