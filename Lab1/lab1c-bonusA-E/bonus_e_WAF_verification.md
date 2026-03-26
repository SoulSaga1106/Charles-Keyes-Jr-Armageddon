1. Confirm WAF logging is enabled (authoritative)

command:
aws wafv2 get-logging-configuration \
  --region us-east-1 \
  --resource-arn arn:aws:wafv2:us-east-1:853169228749:regional/webacl/lochearn-waf01/8d1cf6f1-e029-4be6-a1e4-710c07890ce9

output:
aws-waf-logs-lochearn-webacl01

2. Generate traffic (hits + blocks)

command:
curl -I https://keyesopendoors.com/
curl -I https://app.keyesopendoors.com/
curl -I https://app.keyesopendoors.com/health

output:
HTTP/1.1 200 OK
Date: Tue, 03 Mar 2026 17:40:08 GMT
Content-Type: text/plain; charset=utf-8
Content-Length: 3
Connection: keep-alive
Server: Werkzeug/2.2.3 Python/3.7.16

HTTP/1.1 200 OK
Date: Tue, 03 Mar 2026 17:40:08 GMT
Content-Type: text/plain; charset=utf-8
Content-Length: 3
Connection: keep-alive
Server: Werkzeug/2.2.3 Python/3.7.16

HTTP/1.1 200 OK
Date: Tue, 03 Mar 2026 17:40:09 GMT
Content-Type: text/plain; charset=utf-8
Content-Length: 3
Connection: keep-alive
Server: Werkzeug/2.2.3 Python/3.7.16


3. If CloudWatch Logs destination

command:
aws logs describe-log-streams \
  --region us-east-1 \
  --log-group-name aws-waf-logs-lochearn-webacl01 \
  --order-by LastEventTime \
  --descending

  output:
  "logStreams": [
  {
    "logStreamName": "us-east-1_lochearn-waf01_0",
    "lastEventTimestamp": 1772556980499
  }
]

4. Pull recent WAF events (CloudWatch)

command:
aws logs filter-log-events \
  --region us-east-1 \
  --log-group-name aws-waf-logs-lochearn-webacl01 \
  --max-items 20

  output:
  {
    "events": [
        {
            "logStreamName": "us-east-1_lochearn-waf01_0",
            "timestamp": 1772556979976,
            "message": "{\"timestamp\":1772556979976,\"formatVersion\":1,\"webaclId\":\"arn:aws:wafv2:us-east-1:853169228749:regional/webacl/lochearn-waf01/8d1cf6f1-e029-4be6-a1e4-710c07890ce9\",\"terminatingRuleId\":\"Default_Action\",\"terminatingRuleType\":\"REGULAR\",\"action\":\"ALLOW\",\"terminatingRuleMatchDetails\":[],\"httpSourceName\":\"ALB\",\"httpSourceId\":\"853169228749-app/lochearn-alb01/eb909a1a85a06505\",\"ruleGroupList\":[{\"ruleGroupId\":\"AWS#AWSManagedRulesCommonRuleSet\",\"terminatingRule\":null,\"nonTerminatingMatchingRules\":[],\"excludedRules\":null,\"customerConfig\":null}],\"rateBasedRuleList\":[],\"nonTerminatingMatchingRules\":[],\"requestHeadersInserted\":null,\"responseCodeSent\":null,\"httpRequest\":{\"clientIp\":\"100.16.181.241\",\"country\":\"US\",\"headers\":[{\"name\":\"Host\",\"value\":\"keyesopendoors.com\"},{\"name\":\"User-Agent\",\"value\":\"curl/8.18.0\"},{\"name\":\"Accept\",\"value\":\"*/*\"}],\"uri\":\"/\",\"args\":\"\",\"httpVersion\":\"HTTP/1.1\",\"httpMethod\":\"HEAD\",\"requestId\":\"1-69a712b3-2b755f687647ec04648d43a9\",\"fragment\":\"\",\"scheme\":\"https\",\"host\":\"keyesopendoors.com\"},\"ja3Fingerprint\":\"fae0e5d973c96ae1888b99538efa0363\",\"ja4Fingerprint\":\"t13d2013h1_2b729b4bf6f3_e24568c0d440\"}",
            "ingestionTime": 1772556993624,
            "eventId": "39529341560321723910656820304430527839646774419706544128"
        }

       
    Incident Response Questions:

1) Are 5xx caused by attackers or backend failure?

If WAF logs show many BLOCK actions before 5xx errors then attackers may be causing the issue.
If WAF logs mostly show ALLOW and 5xx still happen then the backend (EC2, app, or RDS) is failing.

2) Do we see WAF blocks spike before ALB 5xx?

 If WAF BLOCK events increase before 5xx errors then the traffic may be malicious.
 If there are no WAF blocks but 5xx increases then the  problem is probaly  the application or database.

3) What paths / IPs are hammering the app?

WAF logs show the clientIp (who) and uri (what page).
If the same IP repeatedly hits the same path then that IP is hammering the app.

4) Is it one client, one ASN, one country, or broad?

If one clientIp repeats, it is likely one source.
If many IPs from the same country appear then it may be a regional pattern.
If many different IPs appear then the traffic is broad.

5) Did WAF mitigate, or are we failing downstream?

If action = BLOCK, WAF stopped the threat.
If action = ALLOW and users still see errors then the backend system is failing after WAF allowed the request.
    