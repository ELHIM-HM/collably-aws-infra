output "ecr_repository_url" {
  description = "Private ECR repository URL used to tag and push the Collably API image."
  value       = module.registry.ecr_repository_url
}

