output "alb_arn" {
  value = aws_lb.lochearn_alb01.arn
}

output "alb_dns_name" {
  value = aws_lb.lochearn_alb01.dns_name
}

output "target_group_arn" {
  value = aws_lb_target_group.lochearn_tg01.arn
}

output "listener_arn" {
  value = aws_lb_listener.lochearn_http_80.arn
}

output "alb_arn_suffix" {
  value = aws_lb.lochearn_alb01.arn_suffix
}

output "target_group_arn_suffix" {
  value = aws_lb_target_group.lochearn_tg01.arn_suffix
}
