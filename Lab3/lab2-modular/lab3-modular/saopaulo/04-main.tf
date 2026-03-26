module "network" {
  source = "../modules/network"

  name_prefix              = local.prefix
  vpc_cidr                 = var.saopaulo_vpc_cidr
  public_subnet_cidrs      = var.saopaulo_public_subnet_cidrs
  private_app_subnet_cidrs = var.saopaulo_private_app_subnet_cidrs
  private_db_subnet_cidrs  = var.saopaulo_private_db_subnet_cidrs
  azs                      = var.saopaulo_azs
}

module "security" {
  source = "../modules/security"

  name_prefix = local.prefix
  vpc_id      = module.network.vpc_id
}

module "compute" {
  source = "../modules/compute"

  name_prefix = local.prefix
  subnet_id   = module.network.private_app_subnet_ids[0]
  ec2_sg_id   = module.security.ec2_sg_id
}

module "alb" {
  source = "../modules/alb"

  name_prefix                = local.prefix
  vpc_id                     = module.network.vpc_id
  public_subnet_ids          = module.network.public_subnet_ids
  alb_sg_id                  = module.security.alb_sg_id
  target_instance_id         = module.compute.instance_id
  origin_verify_header_name  = "X-Major-Key"
  origin_verify_header_value = "lochearn-secret-header-01"
}

module "tgw" {
  source = "../modules/tgw"

  name_prefix = local.prefix
  vpc_id      = module.network.vpc_id
  subnet_ids  = module.network.private_app_subnet_ids
}