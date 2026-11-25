output "ecr_repository_url" {
  description = "Private ECR repository URL for the Collably API."
  value       = aws_ecr_repository.ecr_repository.repository_url
}
