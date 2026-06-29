# variable "aws_region" {
#   type    = string
#   default = "us-east-1"
# }

variable "bucket_name" {
  description = "Globally unique S3 bucket name"
  type        = string
}

variable "dynamodb_table_name" {
  type    = string
  default = "terraform-state-lock"
}