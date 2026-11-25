# Fargate uses this role to pull the ECR image and publish container logs to CloudWatch.
resource "aws_iam_role" "ecs_execution" {
  name        = "collably-ecs-execution-role"
  description = "Allows ECS to perform task execution operations"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }

      Action = "sts:AssumeRole"
    }]
  })
}

# Spring Boot uses this role for AWS API calls. Add permissions as the application needs them.
resource "aws_iam_role" "collably-api-task" {
  name        = "collably-api-task-role"
  description = "Allows Collably API tasks to access AWS resources"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }

      Action = "sts:AssumeRole"
    }]
  })

}


resource "aws_iam_role_policy_attachment" "ecs_execution" {
  role       = aws_iam_role.ecs_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}