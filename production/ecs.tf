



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

resource "aws_ecs_task_definition" "collably-api" {
  family                   = "collably-api"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  cpu    = "512"
  memory = "1024"

  execution_role_arn = aws_iam_role.ecs_execution.arn
  task_role_arn      = aws_iam_role.collably-api-task.arn

  container_definitions = jsonencode([
    {
      name      = "collably-api"
      image     = "${var.registry_url}:0.1.0"
      essential = true

      portMappings = [
        {
          containerPort = 8080
          protocol      = "tcp"
        }
      ]

      # The RDS endpoint already includes the hostname and port.
      environment = [
        {
          name  = "SPRING_DATASOURCE_URL"
          value = "jdbc:postgresql://${aws_db_instance.collably-postgres.endpoint}/collably"
        }
      ]

      # ECS injects individual JSON keys as Spring Boot datasource settings at startup.
      secrets = [
        {
          name      = "SPRING_DATASOURCE_USERNAME"
          valueFrom = "${data.aws_secretsmanager_secret.db-secret.arn}:username::"
        },
        {
          name      = "SPRING_DATASOURCE_PASSWORD"
          valueFrom = "${data.aws_secretsmanager_secret.db-secret.arn}:password::"
        }


      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.api_log_group.name
          "awslogs-region"        = "eu-south-2"
          "awslogs-stream-prefix" = "collably-api"
        }
      }

    }
  ])

}


# One private API task is enough to verify the load-balanced path in shared dev.
resource "aws_ecs_service" "collably-api" {
  name            = "collably-api"
  cluster         = aws_ecs_cluster.collably.id
  task_definition = aws_ecs_task_definition.collably-api.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = [aws_subnet.collably-private-app-a.id, aws_subnet.collably-private-app-b.id]
    security_groups  = [aws_security_group.collably-api-tasks.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.collably-api-tg.arn
    container_name   = "collably-api"
    container_port   = 8080
  }

  # The listener must associate the target group with the ALB before ECS creates the service.
  depends_on = [
    aws_lb_listener.collably-api-listener
  ]
}
