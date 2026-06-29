# output "instance_id" {
#   description = "EC2 instance ID"
#   value       = aws_instance.ssh.id
# }

# output "public_ip" {
#   description = "Public IP for SSH"
#   value       = aws_instance.ssh.public_ip
# }

# output "private_ip" {
#   description = "Private IP"
#   value       = aws_instance.ssh.private_ip
# }

# output "pem_file_path" {
#   description = "Path to PEM file"
#   value       = local_file.pem.filename
# }

# output "key_name" {
#   description = "Key pair name"
#   value       = aws_key_pair.ssh.key_name
# }


output "bastion_instance_id" {
  description = "Bastion EC2 Instance ID"
  value       = aws_instance.bastion.id
}

output "bastion_public_ip" {
  description = "Public IP of Bastion Server"
  value       = aws_instance.bastion.public_ip
}

output "bastion_private_ip" {
  description = "Private IP of Bastion Server"
  value       = aws_instance.bastion.private_ip
}

output "bastion_public_dns" {
  description = "Public DNS of Bastion Server"
  value       = aws_instance.bastion.public_dns
}

output "bastion_role_arn" {
  description = "IAM role ARN of the bastion host — passed to EKS aws-auth configmap"
  value       = aws_iam_role.bastion.arn
}