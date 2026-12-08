variable "aws_region" {
  type        = string
  description = "AWS Region"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for VPC"
}

variable "public_subnet_cidr" {
  type        = map(string)
  description = "CIDR blocks for public subnets, one per AZ (a, b, c)"
}

variable "private_subnet_cidr" {
  type        = map(string)
  description = "CIDR blocks for private subnets, one per AZ (a, b, c)"
}

variable "project" {
  type        = string
  description = "project tag to be used in VPC"
}

variable "env" {
  type        = string
  description = "AWS environment"
}

variable "enable_nat" {
  type        = bool
  default     = false
  description = "Enable NAT gateway creation"
}
