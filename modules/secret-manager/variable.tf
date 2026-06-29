variable "name_tag" {
  type        = string
  description = "Application or project name"
}

variable "environment" {
  type        = string
  description = "Environment name (dev/staging/prod)"
}

variable "secret_description" {
  type        = string
  description = "Description of the secret"
  default     = "Managed by Terraform"
}