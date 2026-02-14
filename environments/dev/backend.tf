# Terraform State Configuration

# S3 backend for storing Terraform state
# Ensure S3 bucket exists before applying Terraform
# First-time setup: Run setup-backend.sh

terraform {
  backend "s3" {
    bucket         = "terraform-state-3tier-001"
    key            = "dev/terraform.tfstate"
    region         = "ap-south-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock-3tier"
  }
}
