############################################
# Lab 2A - origin.<domain> -> ALB
############################################

resource "aws_route53_record" "lochearn_origin_to_alb01" {
  zone_id = local.lochearn_zone_id
  name    = "origin.${var.domain_name}"
  type    = "A"

  alias {
    name                   = aws_lb.lochearn_alb01.dns_name
    zone_id                = aws_lb.lochearn_alb01.zone_id
    evaluate_target_health = true
  }
}