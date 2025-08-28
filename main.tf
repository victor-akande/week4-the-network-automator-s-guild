# 1. Create the Virtual Private Cloud (VPC)
resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr
  tags = {
    Name    = "MyTwoTierVPC"
    Project = var.project_name
  }
}

# 2. Create the Public and Private Subnets
resource "aws_subnet" "public" {
  vpc_id     = aws_vpc.main.id
  cidr_block = var.public_subnet_cidr
  tags = {
    Name    = "PublicSubnet"
    Project = var.project_name
  }
}

resource "aws_subnet" "private" {
  vpc_id     = aws_vpc.main.id
  cidr_block = var.private_subnet_cidr
  tags = {
    Name    = "PrivateSubnet"
    Project = var.project_name
  }
}

# 3. Create and Attach the Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name    = "MyIGW"
    Project = var.project_name
  }
}

# 4. Create an Elastic IP for the NAT Gateway
resource "aws_eip" "nat_eip" {
  domain = "vpc"
  tags = {
    Name    = "NatGatewayElasticIP"
    Project = var.project_name
  }
}

# 5. Create the NAT Gateway in the public subnet
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public.id

  # The NAT Gateway depends on the Internet Gateway for internet access
  depends_on = [aws_internet_gateway.igw]

  tags = {
    Name    = "NatGateway"
    Project = var.project_name
  }
}

# 6. Create Route Tables for public and private traffic
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name    = "PublicRouteTable"
    Project = var.project_name
  }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name    = "PrivateRouteTable"
    Project = var.project_name
  }
}

# 7. Create routes for internet-bound traffic
# Public route: all traffic (0.0.0.0/0) goes to the Internet Gateway
resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

# Private route: all traffic (0.0.0.0/0) goes to the NAT Gateway
resource "aws_route" "private_nat" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat.id
}

# 8. Associate the route tables with their respective subnets
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

# 9. Create Security Groups
# Web Security Group: Allows inbound HTTP/HTTPS from the internet
resource "aws_security_group" "web_sg" {
  name        = "web-security-group"
  description = "Allow inbound HTTP and HTTPS traffic"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTPS from anywhere"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "WebSecurityGroup"
    Project = var.project_name
  }
}

# Private Security Group: Allows inbound traffic from the Web SG
resource "aws_security_group" "private_sg" {
  name        = "private-security-group"
  description = "Allow inbound traffic from the Web SG"
  vpc_id      = aws_vpc.main.id

  # This rule allows traffic on port 8080 ONLY from resources
  # that are part of the 'web_sg' security group.
  ingress {
    description     = "App traffic from Web SG"
    from_port       = 8080 # Example port for an application
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "PrivateSecurityGroup"
    Project = var.project_name
  }
}
