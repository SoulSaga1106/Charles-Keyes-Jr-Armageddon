(Route53 + ACM)
## 1) Confirm Hosted Zone Exists (Route53)

Command

```bash
aws route53 list-hosted-zones-by-name \
  --dns-name keyesopendoors.com \
  --query "HostedZones[].{Name:Name,Id:Id,Private:Config.PrivateZone}" \
  --output table
```

Result

```
| Id                                   | Name                | Private |
|---------------------------------------|---------------------|--------|
| /hostedzone/Z03793272TL3TG1DPE8DP     | keyesopendoors.com. | False  |
```

Verification

A **public Route53 hosted zone exists** for `keyesopendoors.com`.  
The zone ID is:

```
Z03793272TL3TG1DPE8DP
```

This confirms Terraform successfully created or is managing the DNS zone.


## 1a) Retrieve Hosted Zone ID

Command

```bash
aws route53 list-hosted-zones-by-name \
  --dns-name keyesopendoors.com \
  --query "HostedZones[0].Id" \
  --output text
```

Result

```
/hostedzone/Z03793272TL3TG1DPE8DP
```

Verification

The hosted zone ID for `keyesopendoors.com` is:

```
Z03793272TL3TG1DPE8DP
```

This ID is used to query DNS records within the Route 53 zone.


## 2) Confirm App DNS Record Exists

Command

```bash
aws route53 list-resource-record-sets \
  --hosted-zone-id Z03793272TL3TG1DPE8DP \
  --query "ResourceRecordSets[?Name=='app.keyesopendoors.com.']" \
  --output json
```

Result

```json
[
  {
    "Name": "app.keyesopendoors.com.",
    "Type": "A",
    "AliasTarget": {
      "HostedZoneId": "Z35SXDOTRQ7X7K",
      "DNSName": "lochearn-alb01-622925513.us-east-1.elb.amazonaws.com.",
      "EvaluateTargetHealth": true
    }
  }
]
```

Verification

The Route53 hosted zone contains an **A record alias** for:

```
app.keyesopendoors.com
```

The record points to the Application Load Balancer:

```
lochearn-alb01-622925513.us-east-1.elb.amazonaws.com
```

This confirms that DNS routing from the custom domain to the ALB is correctly configured.



## 3) Confirm ACM Certificate Issued

Command

```bash
aws acm describe-certificate \
  --region us-east-1 \
  --certificate-arn arn:aws:acm:us-east-1:853169228749:certificate/6941d3fc-a85b-413a-bf43-c7dd646a82bc \
  --query "Certificate.Status" \
  --output text
```

Result

```text
ISSUED
```

Verification

The ACM certificate status is **ISSUED**, confirming DNS validation succeeded and the certificate is ready for HTTPS on the ALB.


## 4) Confirm HTTPS Works

Command

```bash
curl -I https://app.keyesopendoors.com
```

Result

```
HTTP/1.1 200 OK
Date: Wed, 04 Mar 2026 23:38:27 GMT
Content-Type: text/plain; charset=utf-8
Content-Length: 3
Connection: keep-alive
Server: Werkzeug/2.2.3 Python/3.7.16
```

Verification

The application endpoint `https://app.keyesopendoors.com` successfully returns **HTTP 200 OK**, confirming:

- DNS resolution through Route53
- TLS termination via ACM certificate
- HTTPS listener functioning on the ALB
- Traffic successfully reaching the backend EC2 application