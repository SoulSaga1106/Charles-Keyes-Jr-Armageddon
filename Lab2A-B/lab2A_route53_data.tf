############################################
# Lab 2 — Route53 -> CloudFront
############################################

resource "aws_route53_record" "lochearn_apex_cf" {
  zone_id = local.lochearn_zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.lochearn_cf01.domain_name
    zone_id                = aws_cloudfront_distribution.lochearn_cf01.hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "lochearn_app_cf" {
  zone_id = local.lochearn_zone_id
  name    = "${var.app_subdomain}.${var.domain_name}"
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.lochearn_cf01.domain_name
    zone_id                = aws_cloudfront_distribution.lochearn_cf01.hosted_zone_id
    evaluate_target_health = false
  }
}