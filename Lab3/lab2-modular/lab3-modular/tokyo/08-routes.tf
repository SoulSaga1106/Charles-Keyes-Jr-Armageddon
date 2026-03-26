resource "aws_route" "tokyo_private_app_to_saopaulo" {
  route_table_id         = module.network.private_app_route_table_id
  destination_cidr_block = var.saopaulo_vpc_cidr
  transit_gateway_id     = module.tgw.tgw_id
}

resource "aws_route" "tokyo_private_db_to_saopaulo" {
  route_table_id         = module.network.private_db_route_table_id
  destination_cidr_block = var.saopaulo_vpc_cidr
  transit_gateway_id     = module.tgw.tgw_id
}

resource "aws_ec2_transit_gateway_route" "tokyo_to_saopaulo_tgw_route" {
  destination_cidr_block         = var.saopaulo_vpc_cidr
  transit_gateway_route_table_id = module.tgw.association_default_route_table_id
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_peering_attachment.tokyo_to_saopaulo[0].id
}

resource "aws_vpc_security_group_ingress_rule" "rds_mysql_from_saopaulo" {
  security_group_id = module.security.rds_sg_id
  from_port         = 3306
  to_port           = 3306
  ip_protocol       = "tcp"
  cidr_ipv4         = var.saopaulo_vpc_cidr
}