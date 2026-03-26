############################################
# ALIAS record: apex domain -> ALB
############################################
resource "aws_route53_record" "lochearn_apex_alias01" {
  zone_id = local.lochearn_zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_lb.lochearn_alb01.dns_name
    zone_id                = aws_lb.lochearn_alb01.zone_id
    evaluate_target_health = true
  }
}

############################################
# ALIAS record: app.<domain> -> ALB
############################################
resource "aws_route53_record" "lochearn_app_alias01" {
  zone_id = local.lochearn_zone_id
  name    = "${var.app_subdomain}.${var.domain_name}"
  type    = "A"

  alias {
    name                   = aws_lb.lochearn_alb01.dns_name
    zone_id                = aws_lb.lochearn_alb01.zone_id
    evaluate_target_health = true
  }
}