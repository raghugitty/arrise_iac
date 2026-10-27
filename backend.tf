terraform {
  backend "s3" {
    bucket         = "arrise-terraform-state"
    key            = "environments/dev/ec2/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "arrise-terraform-state-lock"
  }
}
