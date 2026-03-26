output "tokyo_vpc_id" {
  value = module.network.vpc_id
}

output "tokyo_vpc_cidr" {
  value = var.tokyo_vpc_cidr
}

output "tokyo_private_app_route_table_id" {
  value = module.network.private_app_route_table_id
}

output "tokyo_private_db_route_table_id" {
  value = module.network.private_db_route_table_id
}

output "tokyo_tgw_id" {
  value = module.tgw.tgw_id
}

output "tokyo_tgw_attachment_id" {
  value = module.tgw.tgw_attachment_id
}

output "tokyo_to_saopaulo_peering_attachment_id" {
  value = try(aws_ec2_transit_gateway_peering_attachment.tokyo_to_saopaulo[0].id, null)
}