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
  alias = "a"
  region = var.region
  profile = var.account_a_profile

}

provider "aws" {
  alias = "b"
  region = var.region
  profile = var.account_b_profile
}