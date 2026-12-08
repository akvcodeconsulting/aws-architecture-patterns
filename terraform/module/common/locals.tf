# Region comes from the caller's provider, so AZs can't drift from it.
data "aws_region" "current" {}

locals {
  project_prefix        = "${var.project}-${var.env}"
  region                = data.aws_region.current.region
  az_suffixes           = ["1a", "1b", "1c"]
  availability_zones    = [for s in ["a", "b", "c"] : "${local.region}${s}"]
  vpc_name              = "${local.project_prefix}-vpc"
  public_subnet_prefix  = "${local.project_prefix}-pub"
  private_subnet_prefix = "${local.project_prefix}-priv"
  internet_gateway      = "${local.project_prefix}-igw"
  public_route_table    = "${local.project_prefix}-pub-rt"
  private_route_table   = "${local.project_prefix}-priv-rt"
  nat_gateway_1a        = "${local.project_prefix}-1a-natgw"
}
