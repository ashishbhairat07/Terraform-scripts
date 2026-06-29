# variable "aws_region" {
#   type = string
# }

# variable "name_tag" {
#   type = string
# }

# variable "vpc_cidr" {
#   type = string
# }

# variable "bastion_cidr" {
#   type = string
# }

# variable "db_port" {
#   type = number
# }

# variable "subnets" {
#   type = map(object({
#     cidr = string
#     az   = string
#     tier = string
#   }))
# }

# variable "environment" {
#   type = string
# }

# variable "bucket_name" {
#   type = string
# }

# variable "eks_version" {
#   type = string
# }

# variable "node_instance_type" {
#   type = string
# }

# variable "node_desired_size" {
#   type = number
# }

# variable "node_min_size" {
#   type = number
# }

# variable "node_max_size" {
#   type = number
# }

# variable "key_name" {
#   type = string
# }

# variable "ami_id" {
#   description = "AMI ID for bastion server"
#   type        = string
# }

# variable "instance_type" {
#   description = "Bastion EC2 instance type"
#   type        = string
# }

# ─────────────────────────────────────────────────────────────────────────────
# GENERAL
# ─────────────────────────────────────────────────────────────────────────────
variable "name_tag" {
  description = "Prefix for all resource names (e.g. myorg-dev)"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

# ─────────────────────────────────────────────────────────────────────────────
# NETWORKING
# ─────────────────────────────────────────────────────────────────────────────
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "subnets" {
  description = "Subnet configuration map passed to the VPC module"
  type        = any
}

variable "bastion_cidr" {
  description = "Trusted CIDR allowed to SSH into the bastion host"
  type        = string
}

variable "db_port" {
  description = "Database port used in security group rules"
  type        = number
  default     = 5432
}

# ─────────────────────────────────────────────────────────────────────────────
# BASTION / EC2
# ─────────────────────────────────────────────────────────────────────────────
variable "ami_id" {
  description = "AMI ID for the bastion host (Ubuntu 22.04 recommended)"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the bastion host"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "EC2 key pair name for SSH access"
  type        = string
}

# ─────────────────────────────────────────────────────────────────────────────
# S3
# ─────────────────────────────────────────────────────────────────────────────
variable "bucket_name" {
  description = "S3 bucket name for application artifacts"
  type        = string
}

# ─────────────────────────────────────────────────────────────────────────────
# EKS — CLUSTER
# ─────────────────────────────────────────────────────────────────────────────
variable "eks_version" {
  description = "Kubernetes version (e.g. \"1.29\")"
  type        = string
  default     = "1.29"
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days for EKS control-plane logs"
  type        = number
  default     = 90
}

# ─────────────────────────────────────────────────────────────────────────────
# EKS — NODE GROUP
# ─────────────────────────────────────────────────────────────────────────────
variable "node_instance_types" {
  description = "EC2 instance types for the EKS node group (list)"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_capacity_type" {
  description = "ON_DEMAND or SPOT"
  type        = string
  default     = "ON_DEMAND"
}

variable "node_disk_size" {
  description = "Root EBS volume size in GiB for worker nodes"
  type        = number
  default     = 20
}

variable "node_desired_size" {
  description = "Desired node count"
  type        = number
  default     = 2
}

variable "node_min_size" {
  description = "Minimum node count"
  type        = number
  default     = 1
}

variable "node_max_size" {
  description = "Maximum node count"
  type        = number
  default     = 5
}

# ─────────────────────────────────────────────────────────────────────────────
# EKS — ACCESS CONTROL
# ─────────────────────────────────────────────────────────────────────────────
variable "github_org" {
  description = "GitHub organisation name (e.g. myorg)"
  type        = string
}

variable "github_repo" {
  description = "GitHub repository name (e.g. myrepo)"
  type        = string
}

variable "readonly_role_arn" {
  description = "IAM role ARN for read-only cluster access. Leave empty to skip."
  type        = string
  default     = ""
}

variable "map_users" {
  description = "Direct IAM user mappings for aws-auth (prefer roles)"
  type = list(object({
    userarn  = string
    username = string
    groups   = list(string)
  }))
  default = []
}
# ─────────────────────────────────────────────────────────────────────────────
# MONITORING
# ─────────────────────────────────────────────────────────────────────────────
variable "prometheus_storage_size" {
  description = "Prometheus PV size"
  type        = string
  #default     = "10Gi"
}

variable "prometheus_retention" {
  description = "Prometheus data retention period"
  type        = string
  #default     = "7d"
}

variable "grafana_storage_size" {
  description = "Grafana PV size"
  type        = string
  #default     = "2Gi"
}

variable "alertmanager_storage_size" {
  description = "Alertmanager PV size"
  type        = string
  #default     = "2Gi"
}

variable "grafana_admin_password" {
  description = "Grafana admin password"
  type        = string
  sensitive   = true
}



variable "cluster_autoscaler_role_arn" {
  description = "IRSA role ARN for Cluster Autoscaler"
  type        = string
  default     = ""
}

variable "external_dns_role_arn" {
  description = "IRSA role ARN for External DNS"
  type        = string
  default     = ""
}