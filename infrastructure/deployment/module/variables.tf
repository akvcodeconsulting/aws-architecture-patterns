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
  description = "CIDR block for public subnets"
}

variable "private_subnet_cidr" {
  type        = map(string)
  description = "CIDR block for private subnets"
}

variable "project" {
  type    = string
  default = "aws-arch-patterns"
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
