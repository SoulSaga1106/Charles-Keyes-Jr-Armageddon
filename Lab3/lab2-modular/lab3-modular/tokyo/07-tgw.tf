variable "saopaulo_tgw_id" {
  type    = string
  default = "tgw-0071bee8ed1f0a69f"
}

resource "aws_ec2_transit_gateway_peering_attachment" "tokyo_to_saopaulo" {
  count = var.saopaulo_tgw_id == null ? 0 : 1

  transit_gateway_id      = module.tgw.tgw_id
  peer_transit_gateway_id = var.saopaulo_tgw_id
  peer_region             = "sa-east-1"

  tags = {
    Name = "${local.prefix}-to-liberdade-peer01"
  }
}