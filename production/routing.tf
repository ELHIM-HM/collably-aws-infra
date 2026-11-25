resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "main"
  }
}

# AWS manages zone coverage and public IP allocation in automatic mode.
resource "aws_nat_gateway" "nat_gateway" {
  vpc_id            = aws_vpc.main.id
  availability_mode = "regional"
}

resource "aws_route_table" "public_routes" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }
}

resource "aws_route_table_association" "public_route_association_a" {
  subnet_id      = aws_subnet.collably-public-a.id
  route_table_id = aws_route_table.public_routes.id
}

resource "aws_route_table_association" "public_route_association_b" {
  subnet_id      = aws_subnet.collably-public-b.id
  route_table_id = aws_route_table.public_routes.id
}

# The app subnets share one outbound route through Regional NAT.
# The database subnets inherit the VPC main route table for local traffic.
resource "aws_route_table" "private_app_routes" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_gateway.id
  }
}

resource "aws_route_table_association" "private_route_association_a" {
  subnet_id      = aws_subnet.collably-private-app-a.id
  route_table_id = aws_route_table.private_app_routes.id
}

resource "aws_route_table_association" "private_route_association_b" {
  subnet_id      = aws_subnet.collably-private-app-b.id
  route_table_id = aws_route_table.private_app_routes.id
}
