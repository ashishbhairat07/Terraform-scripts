# ─────────────────────────────────────────────────────────────────────────────
# CALLER IDENTITY
# ─────────────────────────────────────────────────────────────────────────────
data "aws_caller_identity" "current" {}

# ─────────────────────────────────────────────────────────────────────────────
# VPC
# ─────────────────────────────────────────────────────────────────────────────
module "vpc" {
  source     = "../../modules/vpc"
  name_tag   = var.name_tag
  vpc_cidr   = var.vpc_cidr
  subnets    = var.subnets
  aws_region = var.aws_region
}

# ─────────────────────────────────────────────────────────────────────────────
# SECURITY GROUPS
# ─────────────────────────────────────────────────────────────────────────────
module "sg" {
  source       = "../../modules/sg"
  name_tag     = var.name_tag
  vpc_id       = module.vpc.vpc_id
  bastion_cidr = var.bastion_cidr
  db_port      = var.db_port
}

# ─────────────────────────────────────────────────────────────────────────────
# KMS KEY
# ─────────────────────────────────────────────────────────────────────────────
resource "aws_kms_key" "main" {
  description             = "${var.name_tag} - main encryption key"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  tags = {
    Name        = "${var.name_tag}-kms-key"
    Environment = var.environment
  }
}

resource "aws_kms_alias" "main" {
  name          = "alias/${var.name_tag}-main"
  target_key_id = aws_kms_key.main.key_id
}

# ─────────────────────────────────────────────────────────────────────────────
# BASTION / JUMP SERVER
# ─────────────────────────────────────────────────────────────────────────────
module "ec2" {
  source = "../../modules/ec2"

  name_tag         = var.name_tag
  ami_id           = var.ami_id
  instance_type    = var.instance_type
  aws_region       = var.aws_region
  eks_cluster_name = "${var.name_tag}-eks-cluster"

  public_subnet_id = values(module.vpc.public_subnet_ids)[0]
  bastion_sg_id    = module.sg.bastion_sg_id

  key_name = var.key_name
}

# ─────────────────────────────────────────────────────────────────────────────
# SECRET MANAGER
# ─────────────────────────────────────────────────────────────────────────────
module "secret_manager" {
  source      = "../../modules/secret-manager"
  name_tag    = var.name_tag
  environment = var.environment
}

# ─────────────────────────────────────────────────────────────────────────────
# S3
# ─────────────────────────────────────────────────────────────────────────────
module "s3" {
  source      = "../../modules/s3"
  bucket_name = var.bucket_name
  name_tag    = var.name_tag
  environment = var.environment
}

# ─────────────────────────────────────────────────────────────────────────────
# EKS
# aws_auth.tf removed from module — kubernetes resources live below instead
# ─────────────────────────────────────────────────────────────────────────────
module "eks" {
  source = "../../modules/eks"

  # General
  name_tag       = var.name_tag
  aws_region     = var.aws_region
  aws_account_id = data.aws_caller_identity.current.account_id

  # Networking
  private_subnet_ids = values(module.vpc.private_app_subnet_ids)

  # Security groups
  eks_cluster_sg_id = module.sg.eks_cluster_sg_id
  eks_node_sg_id    = module.sg.eks_node_sg_id

  # Encryption
  kms_key_arn = aws_kms_key.main.arn

  # Cluster config
  eks_version        = var.eks_version
  log_retention_days = var.log_retention_days

  # Node group
  node_instance_types = var.node_instance_types
  node_capacity_type  = var.node_capacity_type
  node_disk_size      = var.node_disk_size
  node_desired_size   = var.node_desired_size
  node_min_size       = var.node_min_size
  node_max_size       = var.node_max_size
  key_name            = var.key_name

  # Access control
  bastion_role_arn  = module.ec2.bastion_role_arn
  github_org        = var.github_org
  github_repo       = var.github_repo
  readonly_role_arn = var.readonly_role_arn
  map_users         = var.map_users

  depends_on = [module.ec2]
}



module "eks_config" {
  source = "../../modules/eks-config"

  providers = {
    kubernetes = kubernetes   # ← explicitly pass the provider
  }

  cluster_endpoint        = module.eks.cluster_endpoint
  cluster_ca              = module.eks.cluster_certificate_authority
  cluster_name            = module.eks.cluster_name
  aws_region              = var.aws_region

  node_role_arn           = module.eks.node_role_arn
  bastion_role_arn        = module.ec2.bastion_role_arn
  github_actions_role_arn = module.eks.github_actions_role_arn
  readonly_role_arn       = var.readonly_role_arn
  map_users               = var.map_users

  depends_on = [module.eks]   # ← now works because no local provider in module
}


module "helm" {
  source = "../../modules/helm"

  cluster_name                = module.eks.cluster_name
  aws_region                  = var.aws_region
  vpc_id                      = module.vpc.vpc_id
  aws_lbc_role_arn            = module.eks.aws_lbc_role_arn
  external_secrets_role_arn   = module.eks.external_secrets_role_arn
  cluster_autoscaler_role_arn = module.eks.cluster_autoscaler_role_arn  # ← add
  external_dns_role_arn       = module.eks.external_dns_role_arn        # ← add
  grafana_admin_password      = var.grafana_admin_password
  prometheus_storage_size     = var.prometheus_storage_size
  prometheus_retention        = var.prometheus_retention
  grafana_storage_size        = var.grafana_storage_size
  alertmanager_storage_size   = var.alertmanager_storage_size

  depends_on = [module.eks_config]
}



# ─────────────────────────────────────────────────────────────────────────────
# AWS AUTH CONFIGMAP
# Moved here from modules/eks/aws_auth.tf
# Reads directly from module.eks outputs — no data sources needed
# depends_on = [module.eks] ensures cluster exists before this runs
# ─────────────────────────────────────────────────────────────────────────────
# resource "kubernetes_config_map_v1_data" "aws_auth" {
#   depends_on = [module.eks]

#   metadata {
#     name      = "aws-auth"
#     namespace = "kube-system"
#   }
#   force = true
#   data = {
#     mapRoles = yamlencode([
#       {
#         rolearn  = module.eks.node_group_role_arn
#         username = "system:node:{{EC2PrivateDNSName}}"
#         groups   = ["system:bootstrappers", "system:nodes"]
#       },
#       {
#         rolearn  = module.ec2.bastion_role_arn
#         username = "bastion"
#         groups   = ["system:masters"]
#       }
#     ])

#     mapUsers = length(var.map_users) > 0 ? yamlencode(var.map_users) : ""
#   }
# }

# # ─────────────────────────────────────────────────────────────────────────────
# # RBAC — READONLY CLUSTER ROLE BINDING
# # Moved here from modules/eks/aws_auth.tf
# # ─────────────────────────────────────────────────────────────────────────────
# resource "kubernetes_cluster_role_binding_v1" "readonly" {
#   depends_on = [module.eks]

#   metadata {
#     name = "readonly-binding"
#   }

#   role_ref {
#     api_group = "rbac.authorization.k8s.io"
#     kind      = "ClusterRole"
#     name      = "view"
#   }

#   subject {
#     kind      = "Group"
#     name      = "readonly"
#     api_group = "rbac.authorization.k8s.io"
#   }
# }