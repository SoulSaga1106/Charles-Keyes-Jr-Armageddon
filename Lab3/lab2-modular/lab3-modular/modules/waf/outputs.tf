output "web_acl_arn" {
  value = aws_wafv2_web_acl.lochearn_cf_waf01.arn
}

output "web_acl_id" {
  value = aws_wafv2_web_acl.lochearn_cf_waf01.id
}

output "web_acl_name" {
  value = aws_wafv2_web_acl.lochearn_cf_waf01.name
}

output "web_acl_metric_name" {
  value = "${var.name_prefix}-cf-waf01"
}
