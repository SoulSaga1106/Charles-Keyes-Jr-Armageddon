############################################
# Lab 2 CloudFront-only ALB version
############################################

############################################
# Locals
############################################
locals {
  lochearn_fqdn               = "${var.app_subdomain}.${var.domain_name}"
  lochearn_origin_header_name = "X-Major-Key"
}

############################################
# CloudFront origin-facing prefix list
############################################
data "aws_ec2_managed_prefix_list" "lochearn_cloudfront_origin_facing_pl01" {
  name = "com.amazonaws.global.cloudfront.origin-facing"
}

############################################
# ALB Security Group
############################################
resource "aws_security_group" "lochearn_alb_sg01" {
  name        = "${var.project_name}-alb-sg01"
  description = "ALB security group"
  vpc_id      = aws_vpc.lochearn_vpc01.id

  tags = {
    Name = "${var.project_name}-alb-sg01"
  }
}

############################################
# ALB SG Egress (allow ALB -> targets)
############################################
resource "aws_security_group_rule" "lochearn_alb_egress_all01" {
  type              = "egress"
  security_group_id = aws_security_group.lochearn_alb_sg01.id

  description = "Allow all outbound"
  from_port   = 0
  to_port     = 0
  protocol    = "-1"
  cidr_blocks = ["0.0.0.0/0"]
}

############################################
# ALB SG Ingress (CloudFront ONLY)
############################################
resource "aws_security_group_rule" "lochearn_alb_ingress_https_cloudfront_only01" {
  type              = "ingress"
  security_group_id = aws_security_group.lochearn_alb_sg01.id

  description = "Allow 443 only from CloudFront origin-facing prefix list"
  from_port   = 443
  to_port     = 443
  protocol    = "tcp"

  prefix_list_ids = [data.aws_ec2_managed_prefix_list.lochearn_cloudfront_origin_facing_pl01.id]
}

############################################
# Allow ALB -> EC2 app on port 80
############################################
resource "aws_security_group_rule" "lochearn_ec2_ingress_http_from_alb01" {
  type                     = "ingress"
  security_group_id        = aws_security_group.lochearn_ec2_sg01.id
  source_security_group_id = aws_security_group.lochearn_alb_sg01.id

  description = "Allow app traffic from ALB"
  from_port   = 80
  to_port     = 80
  protocol    = "tcp"
}

############################################
# ALB (internet-facing but CLOAKED)
############################################
resource "aws_lb" "lochearn_alb01" {
  name               = "${var.project_name}-alb01"
  load_balancer_type = "application"
  internal           = false

  security_groups = [aws_security_group.lochearn_alb_sg01.id]
  subnets = [
    aws_subnet.lochearn_public_subnets[0].id,
    aws_subnet.lochearn_public_subnets[1].id
  ]

  tags = {
    Name = "${var.project_name}-alb01"
  }
}

############################################
# Target Group
# App is HTTP on port 80 on EC2
############################################
resource "aws_lb_target_group" "lochearn_tg01" {
  name     = "${var.project_name}-tg01"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.lochearn_vpc01.id

  health_check {
    enabled             = true
    healthy_threshold   = 2
    unhealthy_threshold = 2
    interval            = 30
    timeout             = 5
    path                = "/health"
    matcher             = "200"
    protocol            = "HTTP"
  }

  tags = {
    Name = "${var.project_name}-tg01"
  }
}

############################################
# Attach EC2 to Target Group
############################################
resource "aws_lb_target_group_attachment" "lochearn_tg_attach01" {
  target_group_arn = aws_lb_target_group.lochearn_tg01.arn
  target_id        = aws_instance.lochearn_ec2_01.id
  port             = 80
}

############################################
# Listener :80 (redirect only)
############################################
resource "aws_lb_listener" "lochearn_http_listener01" {
  load_balancer_arn = aws_lb.lochearn_alb01.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

############################################
# Listener :443 (Default deny)
############################################
resource "aws_lb_listener" "lochearn_https_listener01" {
  load_balancer_arn = aws_lb.lochearn_alb01.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"

  certificate_arn = aws_acm_certificate_validation.lochearn_alb_cert_validation01.certificate_arn

  default_action {
    type = "fixed-response"

    fixed_response {
      status_code  = "403"
      content_type = "text/plain"
      message_body = "Forbidden"
    }
  }
}