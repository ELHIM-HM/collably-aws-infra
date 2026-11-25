resource "aws_vpc" "main" {
  cidr_block = "10.40.0.0/16"

  # Enable the VPC resolver and support private DNS hostnames for workloads.
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "main_vpc"
  }
}
