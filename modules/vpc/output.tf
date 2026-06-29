output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.this.id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value = {
    for k, v in aws_subnet.this : k => v.id
    if var.subnets[k].tier == "public"
  }
}

output "private_app_subnet_ids" {
  description = "Private app subnet IDs"
  value = {
    for k, v in aws_subnet.this : k => v.id
    if var.subnets[k].tier == "private-app"
  }
}

output "private_db_subnet_ids" {
  description = "Private DB subnet IDs"
  value = {
    for k, v in aws_subnet.this : k => v.id
    if var.subnets[k].tier == "private-db"
  }
}