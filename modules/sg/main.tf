# ─────────────────────────────────────────
# BASTION SECURITY GROUP
# ─────────────────────────────────────────
resource "aws_security_group" "bastion" {
  name        = "${var.name_tag}-bastion-sg"
  description = "Allow SSH from trusted IP only"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH from trusted CIDR"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.bastion_cidr]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.name_tag}-bastion-sg" }
}

# ─────────────────────────────────────────
# ALB SECURITY GROUP — no references to other SGs here
# ─────────────────────────────────────────
resource "aws_security_group" "alb" {
  name        = "${var.name_tag}-alb-sg"
  description = "ALB - accepts HTTP/HTTPS from internet"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.name_tag}-alb-sg" }
}

# ─────────────────────────────────────────
# EKS CLUSTER (CONTROL PLANE) SG — empty, rules added separately below
# ─────────────────────────────────────────
resource "aws_security_group" "eks_cluster" {
  name        = "${var.name_tag}-eks-cluster-sg"
  description = "EKS Control Plane"
  vpc_id      = var.vpc_id

  tags = { Name = "${var.name_tag}-eks-cluster-sg" }
}

# ─────────────────────────────────────────
# EKS WORKER NODE SG — only self-referencing rule inline (no cycle)
# ─────────────────────────────────────────
resource "aws_security_group" "eks_node" {
  name        = "${var.name_tag}-eks-node-sg"
  description = "EKS Worker Nodes"
  vpc_id      = var.vpc_id

  ingress {
    description = "Inter-node communication (pod-to-pod)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }

  tags = { Name = "${var.name_tag}-eks-node-sg" }
}

# ─────────────────────────────────────────
# SECURITY GROUP RULES — separate to break the cycle
# ─────────────────────────────────────────

# ALB → EKS nodes (NodePort range)
resource "aws_security_group_rule" "alb_to_nodes" {
  type                     = "egress"
  description              = "ALB to worker nodes NodePort range"
  from_port                = 30000
  to_port                  = 32767
  protocol                 = "tcp"
  security_group_id        = aws_security_group.alb.id
  source_security_group_id = aws_security_group.eks_node.id
}

# EKS nodes ← ALB (NodePort)
resource "aws_security_group_rule" "nodes_from_alb" {
  type                     = "ingress"
  description              = "NodePort traffic from ALB"
  from_port                = 30000
  to_port                  = 32767
  protocol                 = "tcp"
  security_group_id        = aws_security_group.eks_node.id
  source_security_group_id = aws_security_group.alb.id
}

# EKS nodes ← control plane (kubelet)
resource "aws_security_group_rule" "nodes_from_cluster_kubelet" {
  type                     = "ingress"
  description              = "Kubelet from control plane"
  from_port                = 10250
  to_port                  = 10250
  protocol                 = "tcp"
  security_group_id        = aws_security_group.eks_node.id
  source_security_group_id = aws_security_group.eks_cluster.id
}

# EKS nodes ← control plane (ephemeral ports)
resource "aws_security_group_rule" "nodes_from_cluster_ephemeral" {
  type                     = "ingress"
  description              = "Ephemeral ports from control plane"
  from_port                = 1025
  to_port                  = 65535
  protocol                 = "tcp"
  security_group_id        = aws_security_group.eks_node.id
  source_security_group_id = aws_security_group.eks_cluster.id
}

# EKS nodes ← bastion (SSH)
resource "aws_security_group_rule" "nodes_from_bastion_ssh" {
  type                     = "ingress"
  description              = "SSH from bastion"
  from_port                = 22
  to_port                  = 22
  protocol                 = "tcp"
  security_group_id        = aws_security_group.eks_node.id
  source_security_group_id = aws_security_group.bastion.id
}

# EKS nodes — all outbound
resource "aws_security_group_rule" "nodes_egress_all" {
  type              = "egress"
  description       = "Allow all outbound (NAT GW handles internet)"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.eks_node.id
}

# EKS cluster ← worker nodes (API server)
resource "aws_security_group_rule" "cluster_from_nodes" {
  type                     = "ingress"
  description              = "API server from worker nodes"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.eks_cluster.id
  source_security_group_id = aws_security_group.eks_node.id
}

# EKS cluster ← bastion (kubectl)
resource "aws_security_group_rule" "cluster_from_bastion" {
  type                     = "ingress"
  description              = "kubectl from bastion"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.eks_cluster.id
  source_security_group_id = aws_security_group.bastion.id
}

# EKS cluster — all outbound
resource "aws_security_group_rule" "cluster_egress_all" {
  type              = "egress"
  description       = "Allow all outbound"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.eks_cluster.id
}
