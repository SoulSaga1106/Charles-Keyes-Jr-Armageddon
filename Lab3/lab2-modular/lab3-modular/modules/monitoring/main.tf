############################################
# SNS Topic for alarms
############################################
resource "aws_sns_topic" "lochearn_alarm_topic01" {
  name = "${var.name_prefix}-alarm-topic01"

  tags = {
    Name = "${var.name_prefix}-alarm-topic01"
  }
}

resource "aws_sns_topic_subscription" "lochearn_alarm_email01" {
  count = var.alarm_email != null && trimspace(var.alarm_email) != "" ? 1 : 0

  topic_arn = aws_sns_topic.lochearn_alarm_topic01.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}

############################################
# ALB 5xx Alarm
############################################
resource "aws_cloudwatch_metric_alarm" "lochearn_alb_5xx_alarm01" {
  alarm_name          = "${var.name_prefix}-alb-5xx-alarm01"
  alarm_description   = "Alarm when the ALB generates 5xx responses"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  threshold           = var.alb_5xx_threshold
  period              = var.alb_5xx_period_seconds
  namespace           = "AWS/ApplicationELB"
  metric_name         = "HTTPCode_ELB_5XX_Count"
  statistic           = "Sum"
  treat_missing_data  = "notBreaching"

  dimensions = {
    LoadBalancer = var.alb_arn_suffix
  }

  alarm_actions = [aws_sns_topic.lochearn_alarm_topic01.arn]
  ok_actions    = [aws_sns_topic.lochearn_alarm_topic01.arn]

  tags = {
    Name = "${var.name_prefix}-alb-5xx-alarm01"
  }
}

############################################
# Target unhealthy hosts alarm
############################################
resource "aws_cloudwatch_metric_alarm" "lochearn_tg_unhealthy_alarm01" {
  alarm_name          = "${var.name_prefix}-tg-unhealthy-alarm01"
  alarm_description   = "Alarm when one or more targets are unhealthy"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  threshold           = var.unhealthy_hosts_threshold
  period              = var.unhealthy_hosts_period_seconds
  namespace           = "AWS/ApplicationELB"
  metric_name         = "UnHealthyHostCount"
  statistic           = "Maximum"
  treat_missing_data  = "notBreaching"

  dimensions = {
    LoadBalancer = var.alb_arn_suffix
    TargetGroup  = var.target_group_arn_suffix
  }

  alarm_actions = [aws_sns_topic.lochearn_alarm_topic01.arn]
  ok_actions    = [aws_sns_topic.lochearn_alarm_topic01.arn]

  tags = {
    Name = "${var.name_prefix}-tg-unhealthy-alarm01"
  }
}

############################################
# WAF blocked requests alarm
############################################
resource "aws_cloudwatch_metric_alarm" "lochearn_waf_blocked_alarm01" {
  alarm_name          = "${var.name_prefix}-waf-blocked-alarm01"
  alarm_description   = "Alarm when WAF blocks a spike of requests"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  threshold           = var.waf_blocked_requests_threshold
  period              = var.waf_blocked_requests_period_seconds
  namespace           = "AWS/WAFV2"
  metric_name         = "BlockedRequests"
  statistic           = "Sum"
  treat_missing_data  = "notBreaching"

  dimensions = {
    WebACL       = var.waf_web_acl_metric_name
    ResourceType = "CF"
    Resource     = var.cloudfront_distribution_arn
  }

  alarm_actions = [aws_sns_topic.lochearn_alarm_topic01.arn]
  ok_actions    = [aws_sns_topic.lochearn_alarm_topic01.arn]

  tags = {
    Name = "${var.name_prefix}-waf-blocked-alarm01"
  }
}
