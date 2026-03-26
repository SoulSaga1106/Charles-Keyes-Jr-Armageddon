variable "name_prefix" {
  description = "Naming prefix for resources"
  type        = string
}

variable "alb_dns_name" {
  description = "DNS name of the ALB origin"
  type        = string
}

variable "price_class" {
  description = "CloudFront price class"
  type        = string
  default     = "PriceClass_100"
}

variable "origin_verify_header_name" {
  description = "Secret header name CloudFront adds to origin requests"
  type        = string
}

variable "origin_verify_header_value" {
  description = "Secret header value CloudFront adds to origin requests"
  type        = string
  sensitive   = true
}

variable "waf_web_acl_arn" {
  description = "Optional WAF web ACL ARN for CloudFront"
  type        = string
  default     = null
}

variable "aliases" {
  description = "Alternate domain names for CloudFront"
  type        = list(string)
  default     = []
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN for CloudFront viewer certificate"
  type        = string
  default     = null
}

