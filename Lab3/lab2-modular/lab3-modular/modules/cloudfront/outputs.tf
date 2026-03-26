output "distribution_id" {
  value = aws_cloudfront_distribution.lochearn_cf01.id
}

output "distribution_domain_name" {
  value = aws_cloudfront_distribution.lochearn_cf01.domain_name
}

output "distribution_arn" {
  value = aws_cloudfront_distribution.lochearn_cf01.arn
}

output "distribution_hosted_zone_id" {
  value = aws_cloudfront_distribution.lochearn_cf01.hosted_zone_id
}