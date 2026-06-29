
# # TLS PRIVATE KEY
# resource "tls_private_key" "ssh" {
#   algorithm = "RSA"
#   rsa_bits  = 4096
# }

# # AWS KEY PAIR 
# resource "aws_key_pair" "ssh" {
#   key_name   = "${var.name_tag}-key"
#   public_key = tls_private_key.ssh.public_key_openssh   

#   tags = {
#     Name = "${var.name_tag}-key"
#   }
# }

# # SAVE PEM TO DOWNLOADS 
# resource "local_file" "pem" {
#   content         = tls_private_key.ssh.private_key_pem
#   filename        = pathexpand("~/Downloads/${var.name_tag}-key.pem")  
#   file_permission = "0400"
# }

# # EC2 INSTANCE
# resource "aws_instance" "ssh" {
#   ami                         = var.ami_id
#   instance_type               = var.instance_type
#   subnet_id                   = var.subnet_id
#   vpc_security_group_ids      = [var.sg_id]
#   key_name                    = aws_key_pair.ssh.key_name
#   associate_public_ip_address = true

# user_data = templatefile("${path.module}/scripts/user_data.sh", {
# })
#   tags = {
#     Name = "${var.name_tag}-ec2"
#   }
# } 


#Bastion script
resource "aws_instance" "bastion" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [var.bastion_sg_id]
  key_name                    = var.key_name
  iam_instance_profile        = aws_iam_instance_profile.bastion.name
  associate_public_ip_address = true

  user_data = templatefile("${path.module}/scripts/user_data.sh", {
    kubectl_version  = "v1.29"
    aws_region       = var.aws_region
    eks_cluster_name = var.eks_cluster_name
  })

  user_data_replace_on_change = true # forces instance replacement if script changes

  tags = {
    Name = "${var.name_tag}-bastion"
  }
}