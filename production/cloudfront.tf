

resource "aws_cloudfront_vpc_origin" "collably-api-origin" {
  vpc_origin_endpoint_config {
    name                   = "collably-api-origin"
    arn                    = aws_lb.collably-api-alb.arn
    http_port              = 80
    https_port             = 443
    origin_protocol_policy = "http-only"

    origin_ssl_protocols {
      items    = ["TLSv1.2"]
      quantity = 1
    }
  }
}

