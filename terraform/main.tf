terraform {
  required_version = ">= 1.15.0"

  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Project     = "cloudnative-aws-devops-platform"
      Environment = "portfolio"
      ManagedBy   = "terraform"
    }
  }
}

module "ecr" {
  source = "./ecr"
}

module "vpc" {
  source = "./vpc"
}

module "iam" {
  source = "./iam"
}

module "eks" {
  source = "./eks"

  cluster_name       = "cloudnative-eks"
  kubernetes_version = "1.37"
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.public_subnet_ids
  cluster_role_arn   = module.iam.eks_cluster_role_arn
  node_role_arn      = module.iam.eks_node_role_arn

  node_desired_size = var.eks_node_desired_size
  node_min_size     = var.eks_node_min_size
  node_max_size     = var.eks_node_max_size
}

# ==========================================
# AWS LOAD BALANCER CONTROLLER
# EKS POD IDENTITY ASSOCIATION
# ==========================================

resource "aws_eks_pod_identity_association" "aws_load_balancer_controller" {
  cluster_name    = module.eks.cluster_name
  namespace       = "kube-system"
  service_account = "aws-load-balancer-controller"

  role_arn = module.iam.aws_load_balancer_controller_role_arn

  depends_on = [
    module.eks.pod_identity_agent
  ]
}
module "rds" {
  source = "./rds"
}

output "rds_endpoint" {
  value = module.rds.address
}

output "rds_port" {
  value = module.rds.port
}

output "rds_master_secret_arn" {
  value = module.rds.master_user_secret_arn
}
