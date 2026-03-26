############################################
# Routing
############################################

# Public RT -> IGW
resource "aws_route_table" "lochearn_public_rt01" {
  vpc_id = aws_vpc.lochearn_vpc01.id
  tags   = { Name = "${local.name_prefix}-public-rt01" }
}

resource "aws_route" "lochearn_public_default_route" {
  route_table_id         = aws_route_table.lochearn_public_rt01.id
  destination_cidr_block = local.all_ip_address
  gateway_id             = aws_internet_gateway.lochearn_igw01.id
}

resource "aws_route_table_association" "lochearn_public_rta" {
  count          = length(aws_subnet.lochearn_public_subnets)
  subnet_id      = aws_subnet.lochearn_public_subnets[count.index].id
  route_table_id = aws_route_table.lochearn_public_rt01.id
}

# Private RT -> NAT
resource "aws_route_table" "lochearn_private_rt01" {
  vpc_id = aws_vpc.lochearn_vpc01.id
  tags   = { Name = "${local.name_prefix}-private-rt01" }
}

resource "aws_route_table_association" "lochearn_private_rta" {
  count          = length(aws_subnet.lochearn_private_subnets)
  subnet_id      = aws_subnet.lochearn_private_subnets[count.index].id
  route_table_id = aws_route_table.lochearn_private_rt01.id
}
