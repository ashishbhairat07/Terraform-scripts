# ─────────────────────────────────────────────────────────────────────────────
# CLUSTER — required by aws-load-balancer-controller
# ─────────────────────────────────────────────────────────────────────────────
variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID — required by AWS Load Balancer Controller"
  type        = string
}

# ─────────────────────────────────────────────────────────────────────────────
# IRSA ROLE ARNs
# ─────────────────────────────────────────────────────────────────────────────
variable "aws_lbc_role_arn" {
  description = "IRSA role ARN for AWS Load Balancer Controller"
  type        = string
}

variable "external_secrets_role_arn" {
  description = "IRSA role ARN for External Secrets Operator"
  type        = string
}

# ─────────────────────────────────────────────────────────────────────────────
# MONITORING
# ─────────────────────────────────────────────────────────────────────────────
variable "prometheus_storage_size" {
  description = "Prometheus PV size"
  type        = string
}

variable "prometheus_retention" {
  description = "Prometheus data retention period"
  type        = string
}

variable "grafana_storage_size" {
  description = "Grafana PV size"
  type        = string
}

variable "alertmanager_storage_size" {
  description = "Alertmanager PV size"
  type        = string
}

variable "grafana_admin_password" {
  description = "Grafana admin password — never hardcode"
  type        = string
  sensitive   = true
}


variable "cluster_autoscaler_role_arn" {
  description = "IRSA role ARN for Cluster Autoscaler"
  type        = string
}

variable "external_dns_role_arn" {
  description = "IRSA role ARN for External DNS"
  type        = string
}