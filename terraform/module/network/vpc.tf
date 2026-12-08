module "common" {
  source  = "../common"
  env     = var.env
  project = var.project
}

resource "aws_vpc" "vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = module.common.vpc_name
    Environment = var.env
  }
}

resource "aws_subnet" "public" {
  for_each          = var.public_subnet_cidr
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = each.value
  availability_zone = "${var.aws_region}${substr(each.key, -1, 1)}"

  tags = {
    Name        = "${module.common.public_subnet_prefix}-${each.key}"
    Environment = var.env
  }
}

resource "aws_subnet" "private" {
  for_each          = var.private_subnet_cidr
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = each.value
  availability_zone = "${var.aws_region}${substr(each.key, -1, 1)}"

  tags = {
    Name        = "${module.common.private_subnet_prefix}-${each.key}"
    Environment = var.env
  }
}

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name        = module.common.internet_gateway
    Environment = var.env
  }
}

resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name        = module.common.public_route_table
    Environment = var.env
  }
}

resource "aws_route_table" "private_route_table" {
  vpc_id = aws_vpc.vpc.id
  tags = {
    Name        = module.common.private_route_table
    Environment = var.env
  }
}

resource "aws_route_table_association" "public" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public_route_table.id
}

resource "aws_route_table_association" "private" {
  for_each       = aws_subnet.private
  subnet_id      = each.value.id
  route_table_id = aws_route_table.private_route_table.id
}

resource "aws_eip" "eip" {
  count  = var.enable_nat ? 1 : 0
  domain = "vpc"

  tags = {
    Name        = "${module.common.nat_gateway_1a}-eip"
    Environment = var.env
  }
}

# shortcut: single NAT in 1a, so private egress dies with that AZ; add one per AZ for prd HA.
resource "aws_nat_gateway" "nat_gateway" {
  count         = var.enable_nat ? 1 : 0
  allocation_id = aws_eip.eip[0].id
  subnet_id     = aws_subnet.public["1a"].id
  depends_on    = [aws_internet_gateway.gw]

  tags = {
    Name        = module.common.nat_gateway_1a
    Environment = var.env
  }
}

resource "aws_route" "private_nat" {
  count                  = var.enable_nat ? 1 : 0
  route_table_id         = aws_route_table.private_route_table.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat_gateway[0].id
}