#################################################
# CloudWatch Alarm 
#################################################
# This assumes your app publishes a custom metric:
# Namespace: Lab/<project>
# Metric: DBConnectionErrors
# Unit: Count
# Value increments by 1 per failed DB connect attempt
resource "aws_cloudwatch_metric_alarm" "lochearn_db_conn_errors_alarm01" {
  alarm_name          = "${local.name_prefix}-db-connection-failure" #the name aws will see
  alarm_description   = "Alarm when DB connection errors are more than 3 in 5 minutes"
  comparison_operator = "GreaterThanOrEqualToThreshold" #this the rule to trigger a alarm
  evaluation_periods  = 1                               #If ONE period breaches the alarm triggers.
  period              = 300                             #time window in seconds 300 = 5 min
  statistic           = "Sum"                           #You want the SUM over 5 minutes.
  threshold           = 3
  treat_missing_data  = "notBreaching"
  namespace           = local.cw_metric_namespace
  metric_name         = local.cw_metric_name

  alarm_actions = [aws_sns_topic.lochearn_incident_topic01.arn]
}
