# Main VPC

resource "aws_vpc" "main_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-vpc"
    Tier = "Network"
  })
}

# Internet Gateway

resource "aws_internet_gateway" "main_igw" {
  vpc_id = aws_vpc.main_vpc.id

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-igw"
    Tier = "Network"
  })
}

# Public Subnets

resource "aws_subnet" "public_subnets" {
  count = 2

  vpc_id                  = aws_vpc.main_vpc.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-public-${var.availability_zones[count.index]}"
    Tier = "Public"
  })
}

# Private Web Subnets

resource "aws_subnet" "private_web_subnets" {
  count = 2

  vpc_id                  = aws_vpc.main_vpc.id
  cidr_block              = var.private_web_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-private-web-${var.availability_zones[count.index]}"
    Tier = "Private-Web"
  })
}

# Private Database Subnets

resource "aws_subnet" "private_db_subnets" {
  count = 2

  vpc_id                  = aws_vpc.main_vpc.id
  cidr_block              = var.private_db_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-private-db-${var.availability_zones[count.index]}"
    Tier = "Private-Database"
  })
}

# Elastic IPs for NAT Gateways

resource "aws_eip" "nat_gateway_eips" {
  count = 2

  domain = "vpc"

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-nat-eip-${var.availability_zones[count.index]}"
    Tier = "Network"
  })
}

# NAT Gateways

resource "aws_nat_gateway" "nat_gateways" {
  count = 2

  allocation_id = aws_eip.nat_gateway_eips[count.index].id
  subnet_id     = aws_subnet.public_subnets[count.index].id

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-nat-${var.availability_zones[count.index]}"
    Tier = "Network"
  })

  depends_on = [
    aws_internet_gateway.main_igw
  ]
}

# Public Route Table

resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.main_vpc.id

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-public-rt"
    Tier = "Public"
  })
}

# Default Route to Internet Gateway

resource "aws_route" "public_default_route" {
  route_table_id         = aws_route_table.public_route_table.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main_igw.id
}

# Public Route Table Associations

resource "aws_route_table_association" "public_route_associations" {
  count = 2

  subnet_id      = aws_subnet.public_subnets[count.index].id
  route_table_id = aws_route_table.public_route_table.id
}

# Private Web Route Tables

resource "aws_route_table" "private_web_route_tables" {
  count = 2

  vpc_id = aws_vpc.main_vpc.id

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-private-web-rt-${var.availability_zones[count.index]}"
    Tier = "Private-Web"
  })
}

# Private Web Default Routes to NAT Gateways

resource "aws_route" "private_web_nat_routes" {
  count = 2

  route_table_id         = aws_route_table.private_web_route_tables[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat_gateways[count.index].id
}

# Private Web Route Table Associations

resource "aws_route_table_association" "private_web_route_associations" {
  count = 2

  subnet_id      = aws_subnet.private_web_subnets[count.index].id
  route_table_id = aws_route_table.private_web_route_tables[count.index].id
}

# Database Route Tables

resource "aws_route_table" "private_db_route_tables" {
  count = 2

  vpc_id = aws_vpc.main_vpc.id

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-private-db-rt-${var.availability_zones[count.index]}"
    Tier = "Private-Database"
  })
}

# Database Route Table Associations

resource "aws_route_table_association" "private_db_route_associations" {
  count = 2

  subnet_id      = aws_subnet.private_db_subnets[count.index].id
  route_table_id = aws_route_table.private_db_route_tables[count.index].id
}

