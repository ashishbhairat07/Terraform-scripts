variable "aws_region" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "name_tag" {
  type = string
}

variable "subnets" {
  type = map(object({
    cidr = string
    az   = string
    tier = string
  }))
}