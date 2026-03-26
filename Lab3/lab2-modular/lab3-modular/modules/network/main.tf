############################################
# VPC
############################################
resource "aws_vpc" "lochearn_vpc01" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.name_prefix}-vpc01"
  }
}

############################################
# Internet Gateway
############################################
resource "aws_internet_gateway" "lochearn_igw01" {
  vpc_id = aws_vpc.lochearn_vpc01.id

  tags = {
    Name = "${var.name_prefix}-igw01"
  }
}

############################################
# Public Subnets
############################################
resource "aws_subnet" "lochearn_public_subnets" {
  count = length(var.public_subnet_cidrs)

  vpc_id                  = aws_vpc.lochearn_vpc01.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.azs[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.name_prefix}-public-subnet0${count.index + 1}"
    Tier = "public"
  }
}

############################################
# Private App Subnets
############################################
resource "aws_subnet" "lochearn_private_app_subnets" {
  count = length(var.private_app_subnet_cidrs)

  vpc_id            = aws_vpc.lochearn_vpc01.id
  cidr_block        = var.private_app_subnet_cidrs[count.index]
  availability_zone = var.azs[count.index]

  tags = {
    Name = "${var.name_prefix}-private-app-subnet0${count.index + 1}"
    Tier = "private-app"
  }
}

############################################
# Private DB Subnets
############################################
resource "aws_subnet" "lochearn_private_db_subnets" {
  count = length(var.private_db_subnet_cidrs)

  vpc_id            = aws_vpc.lochearn_vpc01.id
  cidr_block        = var.private_db_subnet_cidrs[count.index]
  availability_zone = var.azs[count.index]

  tags = {
    Name = "${var.name_prefix}-private-db-subnet0${count.index + 1}"
    Tier = "private-db"
  }
}

############################################
# Elastic IP for NAT
############################################
resource "aws_eip" "lochearn_nat_eip01" {
  count  = var.enable_nat_gateway ? 1 : 0
  domain = "vpc"

  tags = {
    Name = "${var.name_prefix}-nat-eip01"
  }
}

############################################
# NAT Gateway
############################################
resource "aws_nat_gateway" "lochearn_natgw01" {
  count = var.enable_nat_gateway ? 1 : 0

  allocation_id = aws_eip.lochearn_nat_eip01[0].id
  subnet_id     = aws_subnet.lochearn_public_subnets[0].id

  tags = {
    Name = "${var.name_prefix}-natgw01"
  }

  depends_on = [aws_internet_gateway.lochearn_igw01]
}

############################################
# Public Route Table
############################################
resource "aws_route_table" "lochearn_public_rt01" {
  vpc_id = aws_vpc.lochearn_vpc01.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.lochearn_igw01.id
  }

  tags = {
    Name = "${var.name_prefix}-public-rt01"
  }
}

############################################
# Private App Route Table
############################################
resource "aws_route_table" "lochearn_private_app_rt01" {
  vpc_id = aws_vpc.lochearn_vpc01.id

  dynamic "route" {
    for_each = var.enable_nat_gateway ? [1] : []
    content {
      cidr_block     = "0.0.0.0/0"
      nat_gateway_id = aws_nat_gateway.lochearn_natgw01[0].id
    }
  }

  lifecycle {
  ignore_changes = [route]
}

  tags = {
    Name = "${var.name_prefix}-private-app-rt01"
  }
}

############################################
# Private DB Route Table
############################################
resource "aws_route_table" "lochearn_private_db_rt01" {
  vpc_id = aws_vpc.lochearn_vpc01.id

  dynamic "route" {
    for_each = var.enable_nat_gateway ? [1] : []
    content {
      cidr_block     = "0.0.0.0/0"
      nat_gateway_id = aws_nat_gateway.lochearn_natgw01[0].id
    }
  }

  lifecycle {
  ignore_changes = [route]
}

  tags = {
    Name = "${var.name_prefix}-private-db-rt01"
  }
}

############################################
# Public Route Table Associations
############################################
resource "aws_route_table_association" "lochearn_public_rta" {
  count = length(aws_subnet.lochearn_public_subnets)

  subnet_id      = aws_subnet.lochearn_public_subnets[count.index].id
  route_table_id = aws_route_table.lochearn_public_rt01.id
}

############################################
# Private App Route Table Associations
############################################
resource "aws_route_table_association" "lochearn_private_app_rta" {
  count = length(aws_subnet.lochearn_private_app_subnets)

  subnet_id      = aws_subnet.lochearn_private_app_subnets[count.index].id
  route_table_id = aws_route_table.lochearn_private_app_rt01.id
}

############################################
# Private DB Route Table Associations
############################################
resource "aws_route_table_association" "lochearn_private_db_rta" {
  count = length(aws_subnet.lochearn_private_db_subnets)

  subnet_id      = aws_subnet.lochearn_private_db_subnets[count.index].id
  route_table_id = aws_route_table.lochearn_private_db_rt01.id
}

############################################
# DB Subnet Group
############################################
resource "aws_db_subnet_group" "lochearn_db_subnet_group01" {
  name       = "${var.name_prefix}-db-subnet-group01"
  subnet_ids = aws_subnet.lochearn_private_db_subnets[*].id

  tags = {
    Name = "${var.name_prefix}-db-subnet-group01"
  }
}