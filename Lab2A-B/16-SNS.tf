############################################
# SNS topic + subscription (incident alerts)
############################################

# Explanation: SNS is the distress beacon—when the DB dies, the galaxy (your inbox) must hear about it.
resource "aws_sns_topic" "lochearn_incident_topic01" {
  name = "${local.name_prefix}-incident-topic"
}

# Explanation: Email subscription = “poor man’s PagerDuty”—still enough to wake you up at 3AM.
resource "aws_sns_topic_subscription" "lochearn_incident_email01" {
  topic_arn = aws_sns_topic.lochearn_incident_topic01.arn
  protocol  = "email"
  endpoint  = "cekdesigns@gmail.com"
}