output "ecr_repository_url" {
  description = "Private ECR repository URL used to tag and push the Collably API image."
  value       = module.registry.ecr_repository_url
}

output "cloudfront_url" {
  description = "Public HTTPS entry point for Collably"
  value       = module.production.cloudfront_url
}

output "frontend_bucket_name" {
  description = "S3 bucket storing the React production build"
  value       = module.production.frontend_bucket_name
}

