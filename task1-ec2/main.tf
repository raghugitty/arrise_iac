terraform {
    required_providers {
      aws = {
        source = "hashicorp/aws"
        version = "~> 5.0"
      }
    }
}

provider "aws" {
    region = var.region
}

module "ec2" {
    source = "./modules/ec2"
    instance = var.instance
    environment = var.environment
    owner = var.owner
}