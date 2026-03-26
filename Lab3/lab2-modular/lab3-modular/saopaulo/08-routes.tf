resource "aws_route" "saopaulo_private_app_to_tokyo" {
  route_table_id         = module.network.private_app_route_table_id
  destination_cidr_block = data.terraform_remote_state.tokyo.outputs.tokyo_vpc_cidr
  transit_gateway_id     = module.tgw.tgw_id
}

resource "aws_ec2_transit_gateway_route" "saopaulo_to_tokyo_tgw_route" {
  destination_cidr_block         = data.terraform_remote_state.tokyo.outputs.tokyo_vpc_cidr
  transit_gateway_route_table_id = module.tgw.association_default_route_table_id
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_peering_attachment_accepter.accept_tokyo_peer.id
}