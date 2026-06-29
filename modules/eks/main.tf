# ─────────────────────────────────────────
# EKS CLUSTER (CONTROL PLANE)
# ─────────────────────────────────────────
resource "aws_eks_cluster" "this" {
  name     = "${var.name_tag}-eks-cluster"
  role_arn = aws_iam_role.eks_cluster.arn
  version  = var.eks_version

  vpc_config {
    subnet_ids             = var.private_subnet_ids
    security_group_ids     = [var.eks_cluster_sg_id]
    endpoint_public_access = true
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy
  ]

  tags = { Name = "${var.name_tag}-eks-cluster" }
}

# # ─────────────────────────────────────────
# # EKS NODE GROUP
# # ─────────────────────────────────────────
# resource "aws_eks_node_group" "this" {
#   cluster_name    = aws_eks_cluster.this.name
#   node_group_name = "${var.name_tag}-worker-nodes"

#   node_role_arn = aws_iam_role.eks_node.arn
#   subnet_ids    = var.private_subnet_ids

#   ami_type      = "AL2_x86_64"
#   capacity_type = var.node_capacity_type
#   disk_size     = var.node_disk_size

#   instance_types = var.node_instance_types

#   scaling_config {
#     desired_size = var.node_desired_size
#     min_size     = var.node_min_size
#     max_size     = var.node_max_size
#   }

#   remote_access {
#     ec2_ssh_key               = var.key_name
#     source_security_group_ids = [var.eks_node_sg_id]
#   }

#   depends_on = [
#     aws_iam_role_policy_attachment.eks_worker_node_policy,
#     aws_iam_role_policy_attachment.eks_cni_policy,
#     aws_iam_role_policy_attachment.eks_ecr_readonly,
#   ]

#   tags = {
#     Name = "${var.name_tag}-worker-nodes"
#   }
# }

# # ─────────────────────────────────────────
# # EKS ADD-ONS
# # ─────────────────────────────────────────
# resource "aws_eks_addon" "vpc_cni" {
#   cluster_name                = aws_eks_cluster.this.name
#   addon_name                  = "vpc-cni"
#   resolve_conflicts_on_create = "OVERWRITE"
#   resolve_conflicts_on_update = "OVERWRITE"
#   depends_on                  = [aws_eks_node_group.this]
#   tags                        = { Name = "${var.name_tag}-vpc-cni" }
# }

# resource "aws_eks_addon" "coredns" {
#   cluster_name                = aws_eks_cluster.this.name
#   addon_name                  = "coredns"
#   resolve_conflicts_on_create = "OVERWRITE"
#   resolve_conflicts_on_update = "OVERWRITE"
#   depends_on                  = [aws_eks_node_group.this]
#   tags                        = { Name = "${var.name_tag}-coredns" }
# }

# resource "aws_eks_addon" "kube_proxy" {
#   cluster_name                = aws_eks_cluster.this.name
#   addon_name                  = "kube-proxy"
#   resolve_conflicts_on_create = "OVERWRITE"
#   resolve_conflicts_on_update = "OVERWRITE"
#   depends_on                  = [aws_eks_node_group.this]
#   tags                        = { Name = "${var.name_tag}-kube-proxy" }
# }

# resource "aws_eks_addon" "ebs_csi_driver" {
#   cluster_name                = aws_eks_cluster.this.name
#   addon_name                  = "aws-ebs-csi-driver"
#   resolve_conflicts_on_create = "OVERWRITE"
#   resolve_conflicts_on_update = "OVERWRITE"
#   service_account_role_arn    = aws_iam_role.ebs_csi.arn
#   depends_on                  = [aws_eks_node_group.this]
#   tags                        = { Name = "${var.name_tag}-ebs-csi-driver" }
# }