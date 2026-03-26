output "sns_topic_arn" {
  value = aws_sns_topic.lochearn_alarm_topic01.arn
}

output "alb_5xx_alarm_name" {
  value = aws_cloudwatch_metric_alarm.lochearn_alb_5xx_alarm01.alarm_name
}

output "tg_unhealthy_alarm_name" {
  value = aws_cloudwatch_metric_alarm.lochearn_tg_unhealthy_alarm01.alarm_name
}

output "waf_blocked_alarm_name" {
  value = aws_cloudwatch_metric_alarm.lochearn_waf_blocked_alarm01.alarm_name
}
