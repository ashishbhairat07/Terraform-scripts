terraform {
  backend "s3" {
    bucket = "terraform-scripts-state-2024"
    key    = "dev/terraform.tfstate" # state file path
    region = "ap-south-1"
    use_lockfile   = true
    encrypt        = true
  }
}