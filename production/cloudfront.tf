data "aws_cloudfront_cache_policy" "disabled" {
  name = "Managed-CachingDisabled"
}

data "aws_cloudfront_cache_policy" "optimized" {
  name = "Managed-CachingOptimized"
}

resource "aws_cloudfront_vpc_origin" "catalog" {
  vpc_origin_endpoint_config {
    name                   = "catalog-api"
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

resource "aws_cloudfront_origin_access_control" "frontend" {
  name                              = "collably-prod-frontend-oac"
  description                       = "Secure CloudFront access to the React frontend bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_origin_request_policy" "catalog" {
  name    = "collably-prod-catalog-request-policy"
  comment = "Forward catalog pagination and filtering parameters"

  cookies_config {
    cookie_behavior = "none"
  }

  headers_config {
    header_behavior = "none"
  }

  query_strings_config {
    query_string_behavior = "all"
  }
}

resource "aws_cloudfront_distribution" "collably" {
  enabled             = true
  is_ipv6_enabled     = true
  comment             = "Collably production distribution"
  default_root_object = "index.html"




  origin {
    domain_name = aws_s3_bucket.frontend.bucket_regional_domain_name
    origin_id   = "frontend-s3"

    origin_access_control_id = aws_cloudfront_origin_access_control.frontend.id
  }

  origin {
    domain_name = aws_lb.collably-api-alb.dns_name
    origin_id   = "catalog-api"

    vpc_origin_config {
      vpc_origin_id = aws_cloudfront_vpc_origin.catalog.id
    }
  }

  default_cache_behavior {
    target_origin_id = "frontend-s3"

    allowed_methods = ["GET", "HEAD"]
    cached_methods  = ["GET", "HEAD"]

    viewer_protocol_policy = "redirect-to-https"

    cache_policy_id = data.aws_cloudfront_cache_policy.disabled.id

    compress = true
  }

  ordered_cache_behavior {
    path_pattern     = "/api/v1/creators"
    target_origin_id = "catalog-api"

    allowed_methods = ["GET", "HEAD"]
    cached_methods  = ["GET", "HEAD"]

    viewer_protocol_policy = "redirect-to-https"

    cache_policy_id = data.aws_cloudfront_cache_policy.disabled.id

    origin_request_policy_id = aws_cloudfront_origin_request_policy.catalog.id

    compress = true
  }

  ordered_cache_behavior {
    path_pattern     = "/assets/*"
    target_origin_id = "frontend-s3"

    allowed_methods = ["GET", "HEAD"]
    cached_methods  = ["GET", "HEAD"]

    viewer_protocol_policy = "redirect-to-https"

    cache_policy_id = data.aws_cloudfront_cache_policy.optimized.id

    compress = true
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  # Remaining configuration goes here.
}



