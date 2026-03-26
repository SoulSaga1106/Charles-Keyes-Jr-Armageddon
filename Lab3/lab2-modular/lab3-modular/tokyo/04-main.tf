module "network" {
  source = "../modules/network"

  name_prefix              = local.prefix
  vpc_cidr                 = var.tokyo_vpc_cidr
  public_subnet_cidrs      = var.tokyo_public_subnet_cidrs
  private_app_subnet_cidrs = var.tokyo_private_app_subnet_cidrs
  private_db_subnet_cidrs  = var.tokyo_private_db_subnet_cidrs
  azs                      = var.tokyo_azs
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

module "database" {
  source = "../modules/database"

  name_prefix          = local.prefix
  db_subnet_group_name = module.network.db_subnet_group_name
  rds_sg_id            = module.security.rds_sg_id
  db_password          = var.db_password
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

module "custom_domain" {
  source = "../modules/custom_domain"

  providers = {
    aws = aws.use1
  }

  fqdn = "${var.app_subdomain}.${var.domain_name}"
}

module "waf" {
  source = "../modules/waf"

  providers = {
    aws = aws.use1
  }

  name_prefix = local.prefix
}

module "cloudfront" {
  source = "../modules/cloudfront"

  providers = {
    aws = aws.use1
  }

  name_prefix                = local.prefix
  alb_dns_name               = module.alb.alb_dns_name
  acm_certificate_arn        = module.custom_domain.certificate_arn
  waf_web_acl_arn            = module.waf.web_acl_arn
  origin_verify_header_name  = "X-Major-Key"
  origin_verify_header_value = "lochearn-secret-header-01"
  aliases                    = ["${var.app_subdomain}.${var.domain_name}"]
}

module "monitoring" {
  source = "../modules/monitoring"

  name_prefix                 = local.prefix
  alarm_email                 = var.alarm_email
  alb_arn_suffix              = module.alb.alb_arn_suffix
  target_group_arn_suffix     = module.alb.target_group_arn_suffix
  cloudfront_distribution_arn = module.cloudfront.distribution_arn
  waf_web_acl_metric_name     = module.waf.web_acl_metric_name
}

module "tgw" {
  source = "../modules/tgw"

  name_prefix = local.prefix
  vpc_id      = module.network.vpc_id
  subnet_ids  = module.network.private_app_subnet_ids
}