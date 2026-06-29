# variable "name_tag" {
#   type = string
# }

# variable "vpc_id" {
#   type = string
# }

# variable "private_subnet_ids" {
#   type = list(string)
# }

# variable "bastion_cidr" {
#   type = string
# }

# variable "eks_version" {
#   type    = string
#   default = "1.29"
# }

# variable "node_instance_type" {
#   type    = string
#   default = "t3.medium"
# }

# variable "node_desired_size" {
#   type    = number
#   default = 2
# }

# variable "node_min_size" {
#   type    = number
#   default = 2
# }

# variable "node_max_size" {
#   type    = number
#   default = 2
# }

# variable "key_name" {
#   type = string
# }
# variable "eks_cluster_sg_id" {
#   description = "EKS cluster security group ID"
#   type        = string
# }

# variable "eks_node_sg_id" {
#   description = "EKS worker node security group ID"
#   type        = string
# }

# ─────────────────────────────────────────────────────────────────────────────
# GENERAL
# ─────────────────────────────────────────────────────────────────────────────
variable "name_tag" {
  description = "Prefix used for all resource names (e.g. myorg-dev)"
  type        = string
}

variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
}

variable "aws_account_id" {
  description = "AWS account ID — used to scope IAM policy resource ARNs"
  type        = string
}

# ─────────────────────────────────────────────────────────────────────────────
# NETWORKING
# ─────────────────────────────────────────────────────────────────────────────
variable "private_subnet_ids" {
  description = "List of private subnet IDs for the EKS cluster and node group"
  type        = list(string)
}

variable "eks_cluster_sg_id" {
  description = "Security group ID attached to the EKS control plane"
  type        = string
}

variable "eks_node_sg_id" {
  description = "Security group ID attached to worker nodes (remote_access allow-list)"
  type        = string
}

# ─────────────────────────────────────────────────────────────────────────────
# EKS CLUSTER
# ─────────────────────────────────────────────────────────────────────────────
variable "eks_version" {
  description = "Kubernetes version for the EKS cluster (e.g. 1.29)"
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN used to encrypt Kubernetes secrets and CloudWatch logs"
  type        = string
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days for control-plane logs"
  type        = number
}

# ─────────────────────────────────────────────────────────────────────────────
# NODE GROUP
# ─────────────────────────────────────────────────────────────────────────────
variable "node_instance_types" {
  description = "List of EC2 instance types for the managed node group"
  type        = list(string)
}

variable "node_capacity_type" {
  description = "Node capacity type: ON_DEMAND or SPOT"
  type        = string
  validation {
    condition     = contains(["ON_DEMAND", "SPOT"], var.node_capacity_type)
    error_message = "node_capacity_type must be ON_DEMAND or SPOT."
  }
}

variable "node_disk_size" {
  description = "Root EBS volume size in GiB for worker nodes"
  type        = number
}

variable "node_desired_size" {
  description = "Desired number of worker nodes"
  type        = number
}

variable "node_min_size" {
  description = "Minimum number of worker nodes"
  type        = number
}

variable "node_max_size" {
  description = "Maximum number of worker nodes"
  type        = number
}

variable "key_name" {
  description = "EC2 key pair name for SSH access to worker nodes via bastion"
  type        = string
}

# ─────────────────────────────────────────────────────────────────────────────
# AWS AUTH / ACCESS CONTROL
# ─────────────────────────────────────────────────────────────────────────────
variable "bastion_role_arn" {
  description = "IAM role ARN of the bastion/jump server — gets cluster-admin in aws-auth"
  type        = string
}

variable "github_org" {
  description = "GitHub organisation name (e.g. myorg) — locks OIDC trust to your org"
  type        = string
}

variable "github_repo" {
  description = "GitHub repository name (e.g. myrepo) — locks OIDC trust to this repo"
  type        = string
}

variable "readonly_role_arn" {
  description = "IAM role ARN for read-only cluster access. Leave empty string to skip."
  type        = string
}

variable "map_users" {
  description = "List of IAM users to map directly in aws-auth"
  type = list(object({
    userarn  = string
    username = string
    groups   = list(string)
  }))
}
