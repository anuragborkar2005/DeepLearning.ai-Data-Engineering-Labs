# Configure the backend for Terraform using AWS
terraform {
  backend "s3" {
    bucket         = <terraform_state_bucket>
    key            = "de-c2w3lab2/terraform.state"
    region         = "us-east-1"
    encrypt        = true
    
  }
}