variable "db_password" {
  description = "RDS MySQL master password passed via GitHub Secrets"
  type        = string
  sensitive   = true
}

variable "my_ip_cidr" {
  description = "Your public IP in CIDR format (e.g., 1.2.3.4/32) for Bastion SSH"
  type        = string
}
