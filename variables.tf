variable "aws_region" {
  description = "The default AWS region to create resources in."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "The project name tag for all resources."
  type        = string
  default     = "Wee4TwoTierVPCTerraform"
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "The CIDR block for the public subnet."
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "The CIDR block for the private subnet."
  type        = string
  default     = "10.0.2.0/24"
}
