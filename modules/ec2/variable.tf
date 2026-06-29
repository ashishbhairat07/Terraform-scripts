# variable "name_tag" {
#     type = string

# }

# variable "ami_id" {
#     type = string  
# }

# variable "instance_type" {
#     type = string

# }

# variable "subnet_id" {
#     type = string

# }

# variable "sg_id" {
#   type = string
# }



variable "name_tag" {
  description = "Project name tag"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for bastion server"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "aws_region" {
  description = "AWS region for bastion and EKS"
  type        = string
}

variable "eks_cluster_name" {
  description = "EKS cluster name for kubeconfig setup"
  type        = string
}

variable "public_subnet_id" {
  description = "Public subnet ID where bastion will launch"
  type        = string
}

variable "bastion_sg_id" {
  description = "Security Group ID for bastion"
  type        = string
}

variable "key_name" {
  description = "EC2 Key Pair Name"
  type        = string
}