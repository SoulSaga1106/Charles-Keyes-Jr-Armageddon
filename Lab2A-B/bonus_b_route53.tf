############################################
# Route53 Hosted Zone
############################################

resource "aws_route53_zone" "lochearn_zone01" {
  count = var.manage_route53_in_terraform ? 1 : 0
  name  = var.domain_name

  lifecycle {
    prevent_destroy = true #Prevents the hosted zone from being destroyed so the nameservers wont change (pain in thee ass)
  }
}
############################################
# ALIAS record: app.<domain> -> ALB
############################################

# resource "aws_route53_record" "lochearn_app_alias01" {
#   zone_id = local.lochearn_zone_id
#   name    = local.lochearn_app_fqdn
#   type    = "A"

#   alias {
#     name                   = aws_lb.lochearn_alb01.dns_name
#     zone_id                = aws_lb.lochearn_alb01.zone_id
#     evaluate_target_health = true
#   }
# }

############################################
# ACM DNS Validation Records (DNS mode)
############################################

############################################
# ACM Certificate Validation (DNS mode)
############################################

# resource "aws_acm_certificate_validation" "lochearn_acm_validation01_dns_bonus" {
#   count           = var.certificate_validation_method == "DNS" ? 1 : 0
#   certificate_arn = aws_acm_certificate.lochearn_acm_cert01.arn

#   validation_record_fqdns = [
#     for r in aws_route53_record.lochearn_acm_validation_records01 : r.fqdn
#   ]
# }