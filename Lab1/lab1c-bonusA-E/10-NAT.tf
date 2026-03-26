############################################
# NAT Gateway
############################################

resource "aws_eip" "lochearn_nat_eip01" {
  domain = "vpc"
  tags   = { Name = "${local.name_prefix}-nat-eip01" }
}

resource "aws_nat_gateway" "lochearn_nat01" {
  allocation_id = aws_eip.lochearn_nat_eip01.id
  subnet_id     = aws_subnet.lochearn_public_subnets[0].id

  tags       = { Name = "${local.name_prefix}-nat01" }
  depends_on = [aws_internet_gateway.lochearn_igw01]
}

resource "aws_route" "lochearn_private_default_route" {
  route_table_id         = aws_route_table.lochearn_private_rt01.id
  destination_cidr_block = local.all_ip_address
  nat_gateway_id         = aws_nat_gateway.lochearn_nat01.id
}
