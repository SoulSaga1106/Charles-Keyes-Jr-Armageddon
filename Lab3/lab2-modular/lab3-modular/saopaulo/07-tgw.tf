resource "aws_ec2_transit_gateway_peering_attachment_accepter" "accept_tokyo_peer" {
  transit_gateway_attachment_id = data.terraform_remote_state.tokyo.outputs.tokyo_to_saopaulo_peering_attachment_id

  tags = {
    Name = "${local.prefix}-accept-peer01"
  }
}