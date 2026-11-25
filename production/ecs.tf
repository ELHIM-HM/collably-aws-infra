resource "aws_ecs_cluster" "collably" {
  name = "collably-cluster"



  # Container Insights collects cluster and task metrics separately from API container logs.
  setting {
    name  = "containerInsights"
    value = "enabled"
  }

  tags = {
    Project     = "Collably"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }

}

# The task definition will use this log group for Spring Boot output via the awslogs driver.
resource "aws_cloudwatch_log_group" "api_log_group" {
  name              = "/ecs/collably/api"
  retention_in_days = 14

}