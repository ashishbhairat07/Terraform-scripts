output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "private_app_subnet_ids" {
  value = module.vpc.private_app_subnet_ids
}

output "private_db_subnet_ids" {
  value = module.vpc.private_db_subnet_ids
}

output "bastion_sg_id" {
  value = module.sg.bastion_sg_id
}

output "alb_sg_id" {
  value = module.sg.alb_sg_id
}

output "eks_cluster_sg_id" {
  value = module.sg.eks_cluster_sg_id
}

output "eks_node_sg_id" {
  value = module.sg.eks_node_sg_id
}

output "bastion_instance_id" {
  value = module.ec2.bastion_instance_id
}

output "bastion_public_ip" {
  value = module.ec2.bastion_public_ip
}

output "bastion_private_ip" {
  value = module.ec2.bastion_private_ip
}

output "bastion_public_dns" {
  value = module.ec2.bastion_public_dns
}

# ── EKS ────────────────────────────────────────────────
output "cluster_name" {
  value = module.eks.cluster_name
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "cluster_certificate_authority" {
  value = module.eks.cluster_certificate_authority
}

output "aws_lbc_role_arn" {
  value = module.eks.aws_lbc_role_arn
}

output "external_secrets_role_arn" {
  value = module.eks.external_secrets_role_arn
}
# output "public_ip" {
#   description = "Use this IP to SSH"
#   value       = module.ec2.public_ip
# }

# output "pem_file_path" {
#   description = "PEM file location"
#   value       = module.ec2.pem_file_path
# }


# output "bastion_public_ip" {
#   value = module.bastion.bastion_public_ip
# }

# output "bastion_private_ip" {
#   value = module.bastion.bastion_private_ip
# }