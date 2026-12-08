terraform {
  backend "s3" {
    bucket       = "akvcc-architecture-patterns-tfstate"
    key          = "infrastructure/akvcc.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true
  }
  required_version = "~> 1.17"
  required_providers {
    aws = {
      version = "~> 6.75"
      source  = "hashicorp/aws"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "network" {
  source              = "../module"
  aws_region          = var.aws_region
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  env                 = var.env
  enable_nat          = var.enable_nat
}
