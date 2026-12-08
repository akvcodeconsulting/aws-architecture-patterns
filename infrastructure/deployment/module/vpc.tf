module "vpc" {
  source              = "../../../terraform/module/network"
  aws_region          = var.aws_region
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  project             = var.project
  env                 = var.env
  enable_nat          = var.enable_nat
}
