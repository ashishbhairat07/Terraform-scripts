# terraform {
#   required_providers {
#     aws = {
#       source  = "hashicorp/aws"
#       version = "~> 5.0"
#     }
#     kubernetes = {
#       source  = "hashicorp/kubernetes"
#       version = "~> 2.0"
#     }
#     null = {
#       source  = "hashicorp/null"
#       version = "~> 3.0"
#     }
#   }
# }

# provider "aws" {
#   region = var.aws_region
# }

# # ─────────────────────────────────────────────────────────────────────────────
# # KUBERNETES PROVIDER
# # Uses exec instead of static token — token auto-refreshes, never expires
# # Reads directly from module.eks outputs — no data sources, no cycle
# # ─────────────────────────────────────────────────────────────────────────────
# provider "kubernetes" {
#   host = module.eks.cluster_endpoint

#   cluster_ca_certificate = base64decode(
#   module.eks.cluster_certificate_authority
#   )

#   exec {
#     api_version = "client.authentication.k8s.io/v1beta1"
#     command     = "aws"
#     args = [
#       "eks", "get-token",
#       "--cluster-name", module.eks.cluster_name,
#       "--region",       var.aws_region
#     ]
#   }
# }
terraform {
  required_providers {

    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }

    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.36"
    }

    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.13"
    }

    null = {
      source  = "hashicorp/null"
      version = "~> 3.2"
    }
  }
}

