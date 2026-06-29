# output "cluster_name" {
#   value = aws_eks_cluster.this.name
# }

# output "cluster_endpoint" {
#   value = aws_eks_cluster.this.endpoint
# }

# output "cluster_version" {
#   value = aws_eks_cluster.this.version
# }

# output "node_group_status" {
#   value = aws_eks_node_group.this.status
# }

# output "kubectl_config_command" {
#   value = "aws eks update-kubeconfig --region <your-region> --name ${aws_eks_cluster.this.name}"
# }

# ─────────────────────────────────────────────────────────────────────────────
# CLUSTER
# ─────────────────────────────────────────────────────────────────────────────
output "cluster_name" {
  description = "EKS cluster name"
  value       = aws_eks_cluster.this.name
}

output "cluster_endpoint" {
  description = "EKS API server endpoint (private — reachable only from within VPC)"
  value       = aws_eks_cluster.this.endpoint
}

output "cluster_version" {
  description = "Kubernetes version running on the cluster"
  value       = aws_eks_cluster.this.version
}

output "cluster_certificate_authority" {
  description = "Base64-encoded cluster CA certificate — used in kubeconfig"
  value       = aws_eks_cluster.this.certificate_authority[0].data
  sensitive   = true
}

output "kubeconfig_command" {
  description = "AWS CLI command to update kubeconfig on the bastion host"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${aws_eks_cluster.this.name}"
}

# ─────────────────────────────────────────────────────────────────────────────
# OIDC / IRSA
# ─────────────────────────────────────────────────────────────────────────────
output "oidc_provider_arn" {
  description = "OIDC provider ARN — pass to any module that creates IRSA roles"
  value       = aws_iam_openid_connect_provider.this.arn
}

output "oidc_issuer_url" {
  description = "OIDC issuer URL (without https://) — used in IRSA trust policy conditions"
  value       = local.oidc_issuer
}

# ─────────────────────────────────────────────────────────────────────────────
# IAM ROLE ARNs — referenced by Helm chart values and other modules
# ─────────────────────────────────────────────────────────────────────────────
output "node_role_arn" {
  description = "IAM role ARN for worker nodes"
  value       = aws_iam_role.eks_node.arn
}

output "ebs_csi_role_arn" {
  description = "IRSA role ARN for the EBS CSI driver service account"
  value       = aws_iam_role.ebs_csi.arn
}

output "aws_lbc_role_arn" {
  description = "IRSA role ARN for the AWS Load Balancer Controller service account"
  value       = aws_iam_role.aws_lbc.arn
}

output "cluster_autoscaler_role_arn" {
  description = "IRSA role ARN for the Cluster Autoscaler service account"
  value       = aws_iam_role.cluster_autoscaler.arn
}

output "external_dns_role_arn" {
  description = "IRSA role ARN for the ExternalDNS service account"
  value       = aws_iam_role.external_dns.arn
}

output "external_secrets_role_arn" {
  description = "IRSA role ARN for the External Secrets Operator service account"
  value       = aws_iam_role.external_secrets.arn
}

output "github_actions_role_arn" {
  description = "IAM role ARN for GitHub Actions OIDC — use as role-to-assume in your workflow"
  value       = aws_iam_role.github_actions.arn
}


output "node_group_role_arn" {
  value = aws_iam_role.eks_node.arn
}