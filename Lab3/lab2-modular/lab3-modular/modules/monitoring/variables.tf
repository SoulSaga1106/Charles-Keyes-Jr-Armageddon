variable "name_prefix" {
  description = "Naming prefix for resources"
  type        = string
}

variable "alb_arn_suffix" {
  description = "ALB ARN suffix for CloudWatch dimensions"
  type        = string
}

variable "target_group_arn_suffix" {
  description = "Target group ARN suffix for CloudWatch dimensions"
  type        = string
}

variable "waf_web_acl_metric_name" {
  description = "WAF metric name from the web ACL visibility config"
  type        = string
}

variable "cloudfront_distribution_arn" {
  description = "CloudFront distribution ARN for WAF metric dimensions"
  type        = string
}

variable "alarm_email" {
  description = "Optional email address for SNS alarm subscription"
  type        = string
  default     = null
}

variable "alb_5xx_threshold" {
  description = "Alarm when ALB 5xx count is greater than or equal to this value"
  type        = number
  default     = 5
}

variable "alb_5xx_period_seconds" {
  description = "Period for ALB 5xx alarm"
  type        = number
  default     = 60
}

variable "unhealthy_hosts_threshold" {
  description = "Alarm when unhealthy hosts are greater than or equal to this value"
  type        = number
  default     = 1
}

variable "unhealthy_hosts_period_seconds" {
  description = "Period for unhealthy host alarm"
  type        = number
  default     = 60
}

variable "waf_blocked_requests_threshold" {
  description = "Alarm when WAF blocked requests are greater than or equal to this value"
  type        = number
  default     = 25
}

variable "waf_blocked_requests_period_seconds" {
  description = "Period for WAF blocked requests alarm"
  type        = number
  default     = 300
}
