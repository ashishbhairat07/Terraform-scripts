resource "aws_eks_node_group" "this" {
  cluster_name    = aws_eks_cluster.this.name
  node_group_name = "${var.name_tag}-worker-nodes"

  node_role_arn = aws_iam_role.eks_node.arn
  subnet_ids    = var.private_subnet_ids

  ami_type      = "AL2_x86_64"
  capacity_type = var.node_capacity_type
  disk_size     = var.node_disk_size

  instance_types = var.node_instance_types

  scaling_config {
    desired_size = var.node_desired_size
    min_size     = var.node_min_size
    max_size     = var.node_max_size
  }

  remote_access {
    ec2_ssh_key               = var.key_name
    source_security_group_ids = [var.eks_node_sg_id]
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_worker_node_policy,
    aws_iam_role_policy_attachment.eks_cni_policy,
    aws_iam_role_policy_attachment.eks_ecr_readonly,
  ]

  tags = {
    Name = "${var.name_tag}-worker-nodes"
  }
}
