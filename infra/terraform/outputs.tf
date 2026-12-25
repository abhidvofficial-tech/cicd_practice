output "ecr_repository_url" {
  description = "Set this as the repository for the Jenkins push and Helm deployment."
  value       = aws_ecr_repository.app.repository_url
}

output "eks_cluster_name" {
  description = "Name of the created EKS cluster."
  value       = module.eks.cluster_name
}

output "eks_cluster_region" {
  description = "AWS region of the created EKS cluster."
  value       = var.aws_region
}

output "kubectl_configure_command" {
  description = "Run this command to configure kubectl for the new cluster."
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks.cluster_name}"
}
