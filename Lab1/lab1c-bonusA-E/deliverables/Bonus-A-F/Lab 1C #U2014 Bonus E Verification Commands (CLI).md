(WAF Logging)

## A) Confirm WAF Logging is Enabled

Command

```bash
aws wafv2 get-logging-configuration \
  --region us-east-1 \
  --resource-arn arn:aws:wafv2:us-east-1:853169228749:regional/webacl/lochearn-waf01/dbc019ee-9cbb-4979-8ac9-e8db2616f413
```

Result

```json
{
  "LoggingConfiguration": {
    "ResourceArn": "arn:aws:wafv2:us-east-1:853169228749:regional/webacl/lochearn-waf01/dbc019ee-9cbb-4979-8ac9-e8db2616f413",
    "LogDestinationConfigs": [
      "arn:aws:logs:us-east-1:853169228749:log-group:aws-waf-logs-lochearn-webacl01"
    ],
    "ManagedByFirewallManager": false,
    "LogType": "WAF_LOGS",
    "LogScope": "CUSTOMER"
  }
}
```

Verification

WAF logging is **enabled** for the WebACL `lochearn-waf01`.

Logs are delivered to the CloudWatch log group:

```
aws-waf-logs-lochearn-webacl01
```

The `LogDestinationConfigs` field contains **exactly one destination**, confirming correct logging configuration.


## B) Generate Traffic (to produce WAF logs)

Command

```bash
curl -I https://keyesopendoors.com/
curl -I https://app.keyesopendoors.com/
```

Result

```
HTTP/1.1 200 OK
Date: Thu, 05 Mar 2026 00:09:25 GMT
Content-Type: text/plain; charset=utf-8
Content-Length: 3
Connection: keep-alive
Server: Werkzeug/2.2.3 Python/3.7.16

HTTP/1.1 200 OK
Date: Thu, 05 Mar 2026 00:09:25 GMT
Content-Type: text/plain; charset=utf-8
Content-Length: 3
Connection: keep-alive
Server: Werkzeug/2.2.3 Python/3.7.16
```

Verification

Traffic successfully reached the ALB and application over HTTPS from both:
- `keyesopendoors.com` (apex)
- `app.keyesopendoors.com` (app subdomain)

This generates requests that WAF can log.


## C1-1) Confirm WAF CloudWatch Log Group Exists

Command

```bash
MSYS_NO_PATHCONV=1 aws logs describe-log-groups \
  --region us-east-1 \
  --log-group-name-prefix "aws-waf-logs-" \
  --query "logGroups[].logGroupName" \
  --output table
```

Result

```
aws-waf-logs-lochearn-webacl01
```

Verification

The CloudWatch Logs log group for WAF logging exists:

`aws-waf-logs-lochearn-webacl01`

This confirms the WAF log destination is present in CloudWatch Logs.

## C1-2) Confirm WAF Log Streams Exist

Command

```bash
MSYS_NO_PATHCONV=1 aws logs describe-log-streams \
  --region us-east-1 \
  --log-group-name "aws-waf-logs-lochearn-webacl01" \
  --order-by LastEventTime \
  --descending \
  --max-items 5
```

Result

```json
{
  "logStreams": [
    {
      "logStreamName": "us-east-1_lochearn-waf01_0",
      "creationTime": 1772630335193,
      "firstEventTimestamp": 1772630321708,
      "lastEventTimestamp": 1772666136164,
      "lastIngestionTime": 1772666154065,
      "arn": "arn:aws:logs:us-east-1:853169228749:log-group:aws-waf-logs-lochearn-webacl01:log-stream:us-east-1_lochearn-waf01_0"
    }
  ]
}
```

Verification

A CloudWatch Logs stream exists for the WAF WebACL:

```
us-east-1_lochearn-waf01_0
```

This confirms that the WAF is actively writing log streams to the CloudWatch log group:

```
aws-waf-logs-lochearn-webacl01
```


## C1-3) Confirm WAF Log Events

Command

```bash
MSYS_NO_PATHCONV=1 aws logs filter-log-events \
  --region us-east-1 \
  --log-group-name "aws-waf-logs-lochearn-webacl01" \
  --max-items 20
```

Result (excerpt)

```json
{
  "logStreamName": "us-east-1_lochearn-waf01_0",
  "action": "ALLOW",
  "httpRequest": {
    "clientIp": "108.175.214.8",
    "country": "US",
    "uri": "/",
    "httpMethod": "GET"
  }
}

{
  "logStreamName": "us-east-1_lochearn-waf01_0",
  "action": "BLOCK",
  "terminatingRuleId": "AWSManagedRulesCommonRuleSet",
  "ruleId": "NoUserAgent_HEADER",
  "httpRequest": {
    "clientIp": "176.65.149.234",
    "country": "NL",
    "uri": "/",
    "httpMethod": "GET"
  }
}
```

Verification

WAF log events are successfully delivered to the CloudWatch log group:

```
aws-waf-logs-lochearn-webacl01
```

The logs show:

- **ALLOW** actions for normal requests
- **BLOCK** actions triggered by managed rules
- Client IP addresses and country information
- Requested URIs and HTTP methods

This confirms the WAF logging pipeline is functioning correctly.