variable "name_tag" {
  description = "Organization name prefix"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID from vpc module"
  type        = string
}

variable "bastion_cidr" {
  description = "Bastion or VPN CIDR for SSH access"
  type        = string
}

variable "db_port" {
  description = "5432 = PostgreSQL | 3306 = MySQL"
  type        = number
}