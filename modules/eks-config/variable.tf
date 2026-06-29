# ─────────────────────────────────────────────────────────────────────────────
# CLUSTER CONNECTION
# Passed from module.eks outputs — needed by kubernetes provider
# ─────────────────────────────────────────────────────────────────────────────
variable "cluster_endpoint" {
  description = "EKS API server endpoint — fed into kubernetes provider host"
  type        = string
}

variable "cluster_ca" {
  description = "Base64-encoded cluster CA cert — base64decode() into provider for TLS"
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster name — passed to aws eks get-token in exec block"
  type        = string
}

variable "aws_region" {
  description = "AWS region — passed to aws eks get-token in exec block"
  type        = string
}

# ─────────────────────────────────────────────────────────────────────────────
# IAM ROLE ARNs — used in aws-auth mapRoles
# ─────────────────────────────────────────────────────────────────────────────
variable "node_role_arn" {
  description = "Worker node IAM role ARN — from module.eks.node_role_arn"
  type        = string
}

variable "bastion_role_arn" {
  description = "Bastion IAM role ARN — from module.ec2.bastion_role_arn"
  type        = string
}

variable "github_actions_role_arn" {
  description = "GitHub Actions OIDC role ARN — from module.eks.github_actions_role_arn"
  type        = string
}

variable "readonly_role_arn" {
  description = "Read-only role ARN — from var.readonly_role_arn. Leave empty string to skip."
  type        = string
  default     = ""
}

variable "map_users" {
  description = "IAM users to map directly in aws-auth. Prefer roles over users."
  type = list(object({
    userarn  = string
    username = string
    groups   = list(string)
  }))
  default = []
}