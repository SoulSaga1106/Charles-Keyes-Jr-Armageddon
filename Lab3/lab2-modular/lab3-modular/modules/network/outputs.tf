output "vpc_id" {
  value = aws_vpc.lochearn_vpc01.id
}

output "public_subnet_ids" {
  value = aws_subnet.lochearn_public_subnets[*].id
}

output "private_app_subnet_ids" {
  value = aws_subnet.lochearn_private_app_subnets[*].id
}

output "private_db_subnet_ids" {
  value = aws_subnet.lochearn_private_db_subnets[*].id
}

output "db_subnet_group_name" {
  value = aws_db_subnet_group.lochearn_db_subnet_group01.name
}

output "internet_gateway_id" {
  value = aws_internet_gateway.lochearn_igw01.id
}

output "nat_gateway_id" {
  value = try(aws_nat_gateway.lochearn_natgw01[0].id, null)
}

output "private_app_route_table_id" {
  value = aws_route_table.lochearn_private_app_rt01.id
}

output "private_db_route_table_id" {
  value = aws_route_table.lochearn_private_db_rt01.id
}

output "public_route_table_id" {
  value = aws_route_table.lochearn_public_rt01.id
}