############################################
# CloudFront origin-facing managed prefix list
############################################
data "aws_ec2_managed_prefix_list" "lochearn_cloudfront_origin_facing_pl01" {
  name = "com.amazonaws.global.cloudfront.origin-facing"
}

############################################
# ALB Security Group
############################################
resource "aws_security_group" "lochearn_alb_sg01" {
  name        = "${var.name_prefix}-alb-sg01"
  description = "Security group for ALB"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.name_prefix}-alb-sg01"
  }
}

resource "aws_vpc_security_group_ingress_rule" "lochearn_alb_http_from_cloudfront" {
  security_group_id = aws_security_group.lochearn_alb_sg01.id
  prefix_list_id    = data.aws_ec2_managed_prefix_list.lochearn_cloudfront_origin_facing_pl01.id
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"

  tags = {
    Name = "${var.name_prefix}-alb-http-from-cloudfront"
  }
}

resource "aws_vpc_security_group_egress_rule" "lochearn_alb_egress_all" {
  security_group_id = aws_security_group.lochearn_alb_sg01.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"

  tags = {
    Name = "${var.name_prefix}-alb-egress-all"
  }
}

############################################
# EC2 Security Group
############################################
resource "aws_security_group" "lochearn_ec2_sg01" {
  name        = "${var.name_prefix}-ec2-sg01"
  description = "Security group for EC2 application instances"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.name_prefix}-ec2-sg01"
  }
}

resource "aws_vpc_security_group_ingress_rule" "lochearn_ec2_app_from_alb" {
  security_group_id            = aws_security_group.lochearn_ec2_sg01.id
  referenced_security_group_id = aws_security_group.lochearn_alb_sg01.id
  from_port                    = var.app_port
  to_port                      = var.app_port
  ip_protocol                  = "tcp"

  tags = {
    Name = "${var.name_prefix}-ec2-app-from-alb"
  }
}

resource "aws_vpc_security_group_egress_rule" "lochearn_ec2_egress_all" {
  security_group_id = aws_security_group.lochearn_ec2_sg01.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"

  tags = {
    Name = "${var.name_prefix}-ec2-egress-all"
  }
}

############################################
# RDS Security Group
############################################
resource "aws_security_group" "lochearn_rds_sg01" {
  name        = "${var.name_prefix}-rds-sg01"
  description = "Security group for RDS"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.name_prefix}-rds-sg01"
  }
}

resource "aws_vpc_security_group_ingress_rule" "lochearn_rds_mysql_from_ec2" {
  security_group_id            = aws_security_group.lochearn_rds_sg01.id
  referenced_security_group_id = aws_security_group.lochearn_ec2_sg01.id
  from_port                    = var.db_port
  to_port                      = var.db_port
  ip_protocol                  = "tcp"

  tags = {
    Name = "${var.name_prefix}-rds-mysql-from-ec2"
  }
}

resource "aws_vpc_security_group_egress_rule" "lochearn_rds_egress_all" {
  security_group_id = aws_security_group.lochearn_rds_sg01.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"

  tags = {
    Name = "${var.name_prefix}-rds-egress-all"
  }
}
