terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.34, < 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "spring-petclinic"
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

module "eks" {
  source = "../../../modules/eks"

  environment                          = var.environment
  cluster_name                         = var.cluster_name
  cluster_version                      = var.cluster_version
  cluster_endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs
  availability_zones                   = var.availability_zones
  vpc_cidr                             = var.vpc_cidr
  public_subnet_cidrs                  = var.public_subnet_cidrs
  private_subnet_cidrs                 = var.private_subnet_cidrs
  single_nat_gateway                   = var.single_nat_gateway
  node_instance_types                  = var.node_instance_types
  node_min_size                        = var.node_min_size
  node_max_size                        = var.node_max_size
  node_desired_size                    = var.node_desired_size
}
