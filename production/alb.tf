# The ALB stays in the private app subnets for the planned CloudFront VPC origin.
resource "aws_lb" "collably-api-alb" {
  name               = "collably-api-alb"
  internal           = true
  load_balancer_type = "application"
  security_groups    = [aws_security_group.lb_sg.id]
  subnets            = [aws_subnet.collably-private-app-a.id, aws_subnet.collably-private-app-b.id]


}


# ECS registers each running Fargate task by its private IP address.
resource "aws_lb_target_group" "collably-api-tg" {
  name        = "collably-api-tg"
  target_type = "ip"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  # Readiness includes PostgreSQL connectivity for the shared dev integration test.
  health_check {
    path                = "/actuator/health/readiness"
    protocol            = "HTTP"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}



# The listener accepts HTTP on port 80 and forwards to Spring Boot on port 8080.
resource "aws_lb_listener" "collably-api-listener" {
  load_balancer_arn = aws_lb.collably-api-alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.collably-api-tg.arn
  }
}