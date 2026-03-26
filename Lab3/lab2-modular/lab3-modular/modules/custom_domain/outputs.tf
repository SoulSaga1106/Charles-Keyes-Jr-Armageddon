output "certificate_arn" {
  value = aws_acm_certificate.lochearn_cf_cert01.arn
}

output "certificate_status" {
  value = aws_acm_certificate.lochearn_cf_cert01.status
}

output "validation_record_name" {
  value = tolist(aws_acm_certificate.lochearn_cf_cert01.domain_validation_options)[0].resource_record_name
}

output "validation_record_type" {
  value = tolist(aws_acm_certificate.lochearn_cf_cert01.domain_validation_options)[0].resource_record_type
}

output "validation_record_value" {
  value = tolist(aws_acm_certificate.lochearn_cf_cert01.domain_validation_options)[0].resource_record_value
}
