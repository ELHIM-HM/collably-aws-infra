output "cloudfront_url" {
  description = "Public HTTPS entry point for Collably"
  value       = "https://${aws_cloudfront_distribution.collably.domain_name}"
}

output "frontend_bucket_name" {
  description = "S3 bucket storing the React production build"
  value       = aws_s3_bucket.frontend.id
}