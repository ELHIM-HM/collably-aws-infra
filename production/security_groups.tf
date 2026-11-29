data "aws_security_group" "cloudfront-origin-sg" {
  vpc_id = aws_vpc.main.id
  filter {
    name   = "group-name"
    values = ["CloudFront-VPCOrigins-Service-SG"]
  }

  depends_on = [aws_vpc.main,aws_cloudfront_vpc_origin.collably-api-origin]

}


resource "aws_security_group" "collably-api-tasks" {
  name        = "collably-api-tasks"
  description = "Security group for Collably API tasks"
  vpc_id      = aws_vpc.main.id
}

resource "aws_security_group" "collably-postgres" {
  name        = "collably-postgres"
  description = "Security group for Collably Postgres"
  vpc_id      = aws_vpc.main.id
}

resource "aws_security_group" "lb_sg" {
  name        = "collably-api-lb"
  description = "Security group for Collably API load balancer"
  vpc_id      = aws_vpc.main.id
}







# Security group references keep PostgreSQL access tied to the tasks as their IPs change.
resource "aws_vpc_security_group_egress_rule" "allow-app-outbound-to-postgres" {
  security_group_id            = aws_security_group.collably-api-tasks.id
  referenced_security_group_id = aws_security_group.collably-postgres.id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}

# Private task ENIs reach ECR and CloudWatch Logs over HTTPS through Regional NAT.
resource "aws_vpc_security_group_egress_rule" "allow-tasks-outbound" {
  security_group_id = aws_security_group.collably-api-tasks.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443

}

# The ALB uses TCP 8080 for forwarded requests and readiness checks.
resource "aws_vpc_security_group_ingress_rule" "allow-inbound-to-tasks" {
  security_group_id            = aws_security_group.collably-api-tasks.id
  referenced_security_group_id = aws_security_group.lb_sg.id

  ip_protocol = "tcp"
  from_port   = 8080
  to_port     = 8080
}

resource "aws_vpc_security_group_ingress_rule" "allow-inbound-to-postgres" {
  security_group_id            = aws_security_group.collably-postgres.id
  referenced_security_group_id = aws_security_group.collably-api-tasks.id

  ip_protocol = "tcp"
  from_port   = 5432
  to_port     = 5432

}





resource "aws_vpc_security_group_egress_rule" "allow-lb-outbound-to-tasks" {
  security_group_id            = aws_security_group.lb_sg.id
  referenced_security_group_id = aws_security_group.collably-api-tasks.id

  ip_protocol = "tcp"
  from_port   = 8080
  to_port     = 8080

}

resource "aws_vpc_security_group_ingress_rule" "allow-inbound-to-lb-from-cloudfront" {
  security_group_id            = aws_security_group.lb_sg.id
  referenced_security_group_id = data.aws_security_group.cloudfront-origin-sg.id

  ip_protocol = "tcp"
  from_port   = 80
  to_port     = 80
}
