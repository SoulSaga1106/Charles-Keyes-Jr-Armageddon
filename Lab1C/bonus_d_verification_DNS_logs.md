1) Check apex record exists
aws route53 list-resource-record-sets \
  --hosted-zone-id Z06527183BLCCFQTFPMWD \
  --query "ResourceRecordSets[?Name=='keyesopendoors.com.']"

  [
    {
        "Name": "keyesopendoors.com.",
        "Type": "A",
        "AliasTarget": {
            "HostedZoneId": "Z35SXDOTRQ7X7K",
            "DNSName": "lochearn-alb01-1608822405.us-east-1.elb.amazonaws.com.",
            "EvaluateTargetHealth": true
        }
    },
    {
        "Name": "keyesopendoors.com.",
        "Type": "NS",
        "TTL": 172800,
        "ResourceRecords": [
            {
                "Value": "ns-385.awsdns-48.com."
            },
            {
                "Value": "ns-1278.awsdns-31.org."
            },
            {
                "Value": "ns-851.awsdns-42.net."
            },
            {
                "Value": "ns-1961.awsdns-53.co.uk."
            }
        ]
    },
    {
        "Name": "keyesopendoors.com.",
        "Type": "SOA",
        "TTL": 900,
        "ResourceRecords": [
            {
                "Value": "ns-385.awsdns-48.com. awsdns-hostmaster.amazon.com. 1 7200 900 1209600 86400"
            }
        ]
    }
]


2) Hit the apex
curl -I https://keyesopendoors.com

HTTP/1.1 200 OK
Date: Tue, 03 Mar 2026 13:11:41 GMT
Content-Type: text/plain; charset=utf-8
Content-Length: 3
Connection: keep-alive
Server: Werkzeug/2.2.3 Python/3.7.16


3) Generate a little traffic for logs
curl -I https://keyesopendoors.com
curl -I https://app.keyesopendoors.com

HTTP/1.1 200 OK
Date: Tue, 03 Mar 2026 13:12:58 GMT
Content-Type: text/plain; charset=utf-8
Content-Length: 3
Connection: keep-alive
Server: Werkzeug/2.2.3 Python/3.7.16

HTTP/1.1 200 OK
Date: Tue, 03 Mar 2026 13:12:58 GMT
Content-Type: text/plain; charset=utf-8
Content-Length: 3
Connection: keep-alive
Server: Werkzeug/2.2.3 Python/3.7.16

4) Check S3 logs arrived
aws s3 ls s3://lochearn-alb-logs-853169228749/alb-access-logs/AWSLogs/853169228749/elasticloadbalancing/ --recursive | head

2026-03-03 07:30:09       1706 alb-access-logs/AWSLogs/853169228749/elasticloadbalancing/us-east-1/2026/03/03/853169228749_elasticloadbalancing_us-east-1_app.lochearn-alb01.eb909a1a85a06505_20260303T1230Z_100.50.171.3_219nsr8o.log.gz
2026-03-03 07:35:09       1209 alb-access-logs/AWSLogs/853169228749/elasticloadbalancing/us-east-1/2026/03/03/853169228749_elasticloadbalancing_us-east-1_app.lochearn-alb01.eb909a1a85a06505_20260303T1235Z_100.50.171.3_yjs0ndxf.log.gz
2026-03-03 07:40:09        359 alb-access-logs/AWSLogs/853169228749/elasticloadbalancing/us-east-1/2026/03/03/853169228749_elasticloadbalancing_us-east-1_app.lochearn-alb01.eb909a1a85a06505_20260303T1240Z_54.175.46.122_244dsd0m.log.gz
2026-03-03 07:45:09       3574 alb-access-logs/AWSLogs/853169228749/elasticloadbalancing/us-east-1/2026/03/03/853169228749_elasticloadbalancing_us-east-1_app.lochearn-alb01.eb909a1a85a06505_20260303T1245Z_54.175.46.122_44zbohqw.log.gz
2026-03-03 07:50:09        398 alb-access-logs/AWSLogs/853169228749/elasticloadbalancing/us-east-1/2026/03/03/853169228749_elasticloadbalancing_us-east-1_app.lochearn-alb01.eb909a1a85a06505_20260303T1250Z_54.175.46.122_36hbt2l7.log.gz
2026-03-03 07:55:09        929 alb-access-logs/AWSLogs/853169228749/elasticloadbalancing/us-east-1/2026/03/03/853169228749_elasticloadbalancing_us-east-1_app.lochearn-alb01.eb909a1a85a06505_20260303T1255Z_100.50.171.3_3q5npess.log.gz
2026-03-03 07:55:09       1558 alb-access-logs/AWSLogs/853169228749/elasticloadbalancing/us-east-1/2026/03/03/853169228749_elasticloadbalancing_us-east-1_app.lochearn-alb01.eb909a1a85a06505_20260303T1255Z_54.175.46.122_1aqvto8r.log.gz
2026-03-03 08:00:09        259 alb-access-logs/AWSLogs/853169228749/elasticloadbalancing/us-east-1/2026/03/03/853169228749_elasticloadbalancing_us-east-1_app.lochearn-alb01.eb909a1a85a06505_20260303T1300Z_100.50.171.3_16diirdf.log.gz
2026-03-03 08:00:09        619 alb-access-logs/AWSLogs/853169228749/elasticloadbalancing/us-east-1/2026/03/03/853169228749_elasticloadbalancing_us-east-1_app.lochearn-alb01.eb909a1a85a06505_20260303T1300Z_54.175.46.122_1q1bd2m3.log.gz
2026-03-03 08:05:09       1525 alb-access-logs/AWSLogs/853169228749/elasticloadbalancing/us-east-1/2026/03/03/853169228749_elasticloadbalancing_us-east-1_app.lochearn-alb01.eb909a1a85a06505_20260303T1305Z_100.50.171.3_iqp3hibd.log.gz

