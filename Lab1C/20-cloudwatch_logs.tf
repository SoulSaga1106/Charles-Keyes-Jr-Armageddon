############################################
# CloudWatch Log Group (app logs)
############################################

resource "aws_cloudwatch_log_group" "lochearn_app_lg01" {
  name              = local.cw_log_group_name
  retention_in_days = 7
}