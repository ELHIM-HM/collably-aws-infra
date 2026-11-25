locals {
  availability_zone_a = "eu-south-2a"
  availability_zone_b = "eu-south-2b"
}

resource "aws_subnet" "collably-public-a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.40.0.0/24"
  availability_zone = local.availability_zone_a

  tags = {
    Name = "collably-public-a"
  }
}

resource "aws_subnet" "collably-public-b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.40.1.0/24"
  availability_zone = local.availability_zone_b

  tags = {
    Name = "collably-public-b"
  }
}

resource "aws_subnet" "collably-private-app-a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.40.10.0/24"
  availability_zone = local.availability_zone_a

  tags = {
    Name = "collably-private-app-a"
  }
}

resource "aws_subnet" "collably-private-app-b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.40.11.0/24"
  availability_zone = local.availability_zone_b

  tags = {
    Name = "collably-private-app-b"
  }
}

resource "aws_subnet" "collably-private-db-a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.40.20.0/24"
  availability_zone = local.availability_zone_a

  tags = {
    Name = "collably-private-db-a"
  }
}

resource "aws_subnet" "collably-private-db-b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.40.21.0/24"
  availability_zone = local.availability_zone_b

  tags = {
    Name = "collably-private-db-b"
  }
}
