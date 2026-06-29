terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# AWS AUTH CONFIGMAP
# Maps IAM roles → Kubernetes RBAC groups
# force = true — patches data block only, never destroys EKS-managed metadata
# ─────────────────────────────────────────────────────────────────────────────
resource "kubernetes_config_map_v1_data" "aws_auth" {
  metadata {
    name      = "aws-auth"
    namespace = "kube-system"
  }

  force = true

  data = {
    mapRoles = yamlencode(concat(
      # ── Worker nodes — required for nodes to join cluster ──────────────────
      [
        {
          rolearn  = var.node_role_arn
          username = "system:node:{{EC2PrivateDNSName}}"
          groups   = ["system:bootstrappers", "system:nodes"]
        }
      ],

      # ── Bastion — full kubectl access from jump server ─────────────────────
      [
        {
          rolearn  = var.bastion_role_arn
          username = "bastion-admin"
          groups   = ["system:masters"]
        }
      ],

      # ── GitHub Actions — CI/CD deploy via OIDC, no static creds ───────────
      [
        {
          rolearn  = var.github_actions_role_arn
          username = "github-actions"
          groups   = ["system:masters"]
        }
      ],

      # ── Read-only — monitoring/audit access, skipped if empty ──────────────
      var.readonly_role_arn != "" ? [
        {
          rolearn  = var.readonly_role_arn
          username = "readonly-user"
          groups   = ["system:view"]
        }
      ] : []
    ))

    mapUsers = length(var.map_users) > 0 ? yamlencode(var.map_users) : ""
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# RBAC — READ-ONLY CLUSTER ROLE BINDING
# Binds system:view group (from aws-auth above) → built-in view ClusterRole
# Without this the readonly mapping exists but has zero actual permissions
# ─────────────────────────────────────────────────────────────────────────────
resource "kubernetes_cluster_role_binding_v1" "readonly" {
  metadata {
    name = "readonly-binding"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "view"
  }

  subject {
    kind      = "Group"
    name      = "system:view"
    api_group = "rbac.authorization.k8s.io"
  }
}