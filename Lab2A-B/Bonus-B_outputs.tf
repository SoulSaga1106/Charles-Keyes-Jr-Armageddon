# # Explanation: Outputs are the mission coordinates — where to point your browser and your blasters.
# output "lochearn_alb_dns_name" {
#   value = aws_lb.lochearn_alb01.dns_name
# }

# output "lochearn_app_fqdn" {
#   value = "${var.app_subdomain}.${var.domain_name}"
# }

# output "lochearn_target_group_arn" {
#   value = aws_lb_target_group.lochearn_tg01.arn
# }

# output "lochearn_acm_cert_arn" {
#   value = aws_acm_certificate.lochearn_acm_cert01.arn
# }

# output "lochearn_waf_arn" {
#   value = var.enable_waf ? aws_wafv2_web_acl.lochearn_waf01[0].arn : null
# }

# output "lochearn_dashboard_name" {
#   value = aws_cloudwatch_dashboard.lochearn_dashboard01.dashboard_name
# }