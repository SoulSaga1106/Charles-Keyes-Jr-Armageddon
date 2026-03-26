(DNS + Logs)

# Lab 1C — Bonus D Verification (DNS + Logs)

## 1) Verify Apex Record Exists (Route53)

Command

```bash
aws route53 list-resource-record-sets \
  --hosted-zone-id Z03793272TL3TG1DPE8DP \
  --query "ResourceRecordSets[?Name=='keyesopendoors.com.']" \
  --output json
```

Result

```json
[
  {
    "Name": "keyesopendoors.com.",
    "Type": "A",
    "AliasTarget": {
      "HostedZoneId": "Z35SXDOTRQ7X7K",
      "DNSName": "lochearn-alb01-622925513.us-east-1.elb.amazonaws.com.",
      "EvaluateTargetHealth": true
    }
  },
  {
    "Name": "keyesopendoors.com.",
    "Type": "NS",
    "TTL": 172800,
    "ResourceRecords": [
      { "Value": "ns-1355.awsdns-41.org." },
      { "Value": "ns-799.awsdns-35.net." },
      { "Value": "ns-1695.awsdns-19.co.uk." },
      { "Value": "ns-96.awsdns-12.com." }
    ]
  },
  {
    "Name": "keyesopendoors.com.",
    "Type": "SOA",
    "TTL": 900,
    "ResourceRecords": [
      { "Value": "ns-1355.awsdns-41.org. awsdns-hostmaster.amazon.com. 1 7200 900 1209600 86400" }
    ]
  }
]
```

Verification

The apex domain `keyesopendoors.com` has an **A record Alias** pointing to the ALB:

`lochearn-alb01-622925513.us-east-1.elb.amazonaws.com`

This confirms DNS routing for the root domain is configured correctly in Route53.

## 2) Get ALB ARN (for logging attribute checks)

Command

```bash
aws elbv2 describe-load-balancers \
  --region us-east-1 \
  --names lochearn-alb01 \
  --query "LoadBalancers[0].LoadBalancerArn" \
  --output text
```

Result

```text
arn:aws:elasticloadbalancing:us-east-1:853169228749:loadbalancer/app/lochearn-alb01/779a25431dac56a6
```

Verification

The Application Load Balancer ARN was retrieved successfully and will be used to confirm ALB access logging attributes.


## 3) Verify ALB Logging Attributes

Command

```bash
aws elbv2 describe-load-balancer-attributes \
  --region us-east-1 \
  --load-balancer-arn arn:aws:elasticloadbalancing:us-east-1:853169228749:loadbalancer/app/lochearn-alb01/779a25431dac56a6 \
  --query "Attributes[?Key=='access_logs.s3.enabled' || Key=='access_logs.s3.bucket' || Key=='access_logs.s3.prefix']" \
  --output table
```

Result

```
Key                       Value
----------------------------------------------
access_logs.s3.enabled    false
access_logs.s3.bucket     lochearn-alb-logs-853169228749
access_logs.s3.prefix     alb-access-logs
```

Verification

The ALB is configured with an S3 bucket and prefix for access logs:

Bucket  
`lochearn-alb-logs-853169228749`

Prefix  
`alb-access-logs`

Logging is currently **disabled (`false`)**, which matches the Terraform variable configuration:

```
enable_alb_access_logs = false
```

This prevents Terraform destroy failures caused by non-empty S3 log buckets during the lab lifecycle.


## 4) Generate Traffic to ALB

Command

```bash
curl -I https://keyesopendoors.com
curl -I https://app.keyesopendoors.com
```

Result

```
HTTP/1.1 200 OK
Date: Wed, 04 Mar 2026 23:57:32 GMT
Content-Type: text/plain; charset=utf-8
Content-Length: 3
Connection: keep-alive
Server: Werkzeug/2.2.3 Python/3.7.16

HTTP/1.1 200 OK
Date: Wed, 04 Mar 2026 23:57:32 GMT
Content-Type: text/plain; charset=utf-8
Content-Length: 3
Connection: keep-alive
Server: Werkzeug/2.2.3 Python/3.7.16
```

Verification

Both the **apex domain** and the **application subdomain** successfully returned **HTTP 200 OK**, confirming:

- DNS resolution via Route53
- HTTPS termination via ACM certificate
- ALB routing functioning
- Backend EC2 application reachable

Traffic was successfully generated to create potential ALB access log entries.


## 5) Verify ALB Access Logs in S3

Command

```bash
aws s3 ls s3://lochearn-alb-logs-853169228749/AWSLogs/853169228749/elasticloadbalancing/ \
  --recursive | head
```

Result

```
An error occurred (NoSuchBucket) when calling the ListObjectsV2 operation:
The specified bucket does not exist
```

Verification

The ALB access logs bucket does not exist because Terraform logging was disabled using:

```
enable_alb_access_logs = false
```

When this variable is set to `false`, Terraform removes the S3 log bucket and disables ALB access logging to prevent destroy failures caused by non-empty log buckets.

This behavior is expected in the lab lifecycle.




