terraform {
    
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  required_version = ">= 1.3.0"
}

provider "aws" {
  region  = var.region
  profile = var.account_a_profile
}

data "aws_caller_identity" "current" {
  provider = aws
}

data "aws_vpcs" "default" {
  provider = aws
  default = true
}


data "aws_subnets" "default" {
    provider = aws
    filter {
        name   = "vpc-id"
        values = [data.aws_vpcs.default.id]
    }
}

## ecr
resource "aws_ecr_repository" "app" {
  name     = "arrise-app"
  image_scanning_configuration {
    scan_on_push = true

  }
  force_delete = true
}

resource "aws_s3_bucket" "bucket" {
  bucket = "arrise-build-artifacts-${data.aws_caller_identity.current.account_id}"
  force_destroy = true

}

resource "aws_s3_bucket_public_access_block" "bucket" {
  bucket = aws_s3_bucket.bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}