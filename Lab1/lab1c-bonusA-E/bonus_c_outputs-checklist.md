1) Confirm hosted zone exists
aws route53 list-hosted-zones-by-name \
  --dns-name keyesopendoors.com \
  --query "HostedZones[].Id" \
  --output text

  /hostedzone/Z06527183BLCCFQTFPMWD

  2) Confirm app record exists
aws route53 list-resource-record-sets \
  --hosted-zone-id Z06527183BLCCFQTFPMWD \
  --query "ResourceRecordSets[?Name=='app.keyesopendoors.com.']"

  [
    {
        "Name": "app.keyesopendoors.com.",
        "Type": "A",
        "AliasTarget": {
            "HostedZoneId": "Z35SXDOTRQ7X7K",
            "DNSName": "lochearn-alb01-1608822405.us-east-1.elb.amazonaws.com.",
            "EvaluateTargetHealth": true
        }
    }
]

3) Confirm certificate issued
aws acm describe-certificate \
  --region us-east-1 \
  --certificate-arn arn:aws:acm:us-east-1:853169228749:certificate/f57f6677-189f-4ac1-b759-9fd4f60e8a6a \
  --query "Certificate.Status" \
  --output text

  ISSUED


4) Confirm HTTPS works
curl -I https://app.keyesopendoors.com

HTTP/1.1 200 OK
Date: Tue, 03 Mar 2026 12:05:57 GMT
Content-Type: text/plain; charset=utf-8
Content-Length: 3
Connection: keep-alive
Server: Werkzeug/2.2.3 Python/3.7.16
