############################################
# ACM Certificate for ALB
############################################
resource "aws_acm_certificate" "lochearn_alb_cert01" {
  domain_name = var.domain_name

  subject_alternative_names = [
    "${var.app_subdomain}.${var.domain_name}",
    "origin.${var.domain_name}"
  ]

  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "${var.project_name}-alb-cert01"
  }
}

############################################
# Route53 validation records
# Use EXISTING hosted zone by exact hosted zone ID
############################################
resource "aws_route53_record" "lochearn_alb_cert_validation_records01" {
  allow_overwrite = true

  for_each = {
    for dvo in aws_acm_certificate.lochearn_alb_cert01.domain_validation_options :
    dvo.domain_name => {
      name   = dvo.resource_record_name
      type   = dvo.resource_record_type
      record = dvo.resource_record_value
    }
  }

  zone_id = local.lochearn_zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.record]
}

resource "aws_acm_certificate_validation" "lochearn_alb_cert_validation01" {
  certificate_arn = aws_acm_certificate.lochearn_alb_cert01.arn
  validation_record_fqdns = [
    for r in aws_route53_record.lochearn_alb_cert_validation_records01 : r.fqdn
  ]
}