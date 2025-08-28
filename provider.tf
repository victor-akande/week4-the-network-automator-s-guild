terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Pull the region from the variables.tf file
provider "aws" {
  region = var.aws_region
}
