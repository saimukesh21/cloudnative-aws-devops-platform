
output "vpc_id" {
  value = module.vpc.vpc_id
}

output "ecr_repository_url" {
  value = module.ecr.ecr_repository_url
}

output "eks_cluster_name" {
  value = module.eks.cluster_name
}
output "jenkins_user_arn" {
  value = module.iam.jenkins_user_arn
}