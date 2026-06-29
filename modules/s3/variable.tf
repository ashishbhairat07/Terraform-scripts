variable "bucket_name" {
  description = "Unique name for the S3 bucket."
  type        = string
}

variable "name_tag" {
  description = "Prefix for the Name tag. Final tag = <name_tag>-s3-bkt."
  type        = string
}

variable "environment" {
  description = "Environment (dev / staging / prod)."
  type        = string
}