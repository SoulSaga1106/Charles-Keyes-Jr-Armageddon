output "saopaulo_vpc_id" {
  value = module.network.vpc_id
}

output "saopaulo_vpc_cidr" {
  value = var.saopaulo_vpc_cidr
}

output "saopaulo_private_app_subnet_ids" {
  value = module.network.private_app_subnet_ids
}

output "saopaulo_tgw_id" {
  value = module.tgw.tgw_id
}

output "saopaulo_tgw_attachment_id" {
  value = module.tgw.tgw_attachment_id
}

output "saopaulo_instance_id" {
  value = module.compute.instance_id
}

output "saopaulo_alb_dns_name" {
  value = module.alb.alb_dns_name
}