terraform {
  backend "s3" {
    bucket = "finance-me"
    key = "devops/terraform.tfstate"
    region = "us-east-1"
    dynamodb_table = "finance-me-lock"
    encrypt = true
  }
}
