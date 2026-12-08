variable "aws_region" {
  default = "eu-west-1"
}

variable "vpc_cidr" {
  type        = string
  default     = "10.10.0.0/20"
  description = "CIDR block for VPC"
}

variable "public_subnet_cidr" {
  type = map(string)
  default = {
    "1a" = "10.10.0.0/24"
    "1b" = "10.10.1.0/24"
    "1c" = "10.10.2.0/24"
  }
  description = "CIDR block for public subnets"
}

variable "private_subnet_cidr" {
  type = map(string)
  default = {
    "1a" = "10.10.4.0/22"
    "1b" = "10.10.8.0/22"
    "1c" = "10.10.12.0/22"
  }
  description = "CIDR block for private subnets"
}

variable "env" {
  type    = string
  default = "dev"
}
variable "enable_nat" {
  type        = bool
  default     = false
  description = "Enable NAT gateway (~$35/month); set true when private subnets need internet egress"
}
