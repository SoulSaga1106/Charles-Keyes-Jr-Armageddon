
1A) Direct ALB access should fail  

```
curl -I https://lochearn-alb01-622925513.us-east-1.elb.amazonaws.com
```

Result (PASS):

$ curl -I https://lochearn-alb01-622925513.us-east-1.elb.amazonaws.com
curl: (28) Failed to connect to lochearn-alb01-622925513.us-east-1.elb.amazonaws.com port 443 after 21336 ms: Could not connect to server

## 1B) CloudFront access should succeed

```
curl -I https://keyesopendoors.com/health
curl -I https://app.keyesopendoors.com/health
```

Result (PASS):

```
$ curl -I https://keyesopendoors.com/health
curl -I https://app.keyesopendoors.com/health
HTTP/1.1 200 OK
Content-Type: text/plain; charset=utf-8
Content-Length: 3
Connection: keep-alive
Date: Thu, 05 Mar 2026 15:24:29 GMT
Server: Werkzeug/2.2.3 Python/3.7.16
X-Cache: Miss from cloudfront
Via: 1.1 cdbbcd70735de4c554b3d02a12c5bea0.cloudfront.net (CloudFront)
X-Amz-Cf-Pop: PHL51-P1
X-Amz-Cf-Id: fJtm2C48ohb4yhfpmmyfP08R1ZXZWJtfbOnoA_CdSepqUDwl7fzd_A==

HTTP/1.1 200 OK
Content-Type: text/plain; charset=utf-8
Content-Length: 3
Connection: keep-alive
Date: Thu, 05 Mar 2026 15:24:29 GMT
Server: Werkzeug/2.2.3 Python/3.7.16
X-Cache: Miss from cloudfront
Via: 1.1 2a78cba32e1e70413cb851835f0eb89c.cloudfront.net (CloudFront)
X-Amz-Cf-Pop: PHL51-P1
X-Amz-Cf-Id: Fug-6bMAsA6cisi2Xlj9VIYV1zMrFsl8Hugm_vXVU1paFdxp5gfHOA==

```


## 2. WAF Moved to Cloudfront

```
$ aws wafv2 get-web-acl \
  --name lochearn-cf-waf01 \
  --scope CLOUDFRONT \
  --id 817285a4-1b90-4369-8469-0f79c36df287
{
    "WebACL": {
        "Name": "lochearn-cf-waf01",
        "Id": "817285a4-1b90-4369-8469-0f79c36df287",
        "ARN": "arn:aws:wafv2:us-east-1:853169228749:global/webacl/lochearn-cf-waf01/817285a4-1b90-4369-8469-0f79c36df287",
        "DefaultAction": {
            "Allow": {}
        },
        "Description": "",
        "Rules": [
            {
                "Name": "AWSManagedCommon",
                "Priority": 1,
                "Statement": {
                    "ManagedRuleGroupStatement": {
                        "VendorName": "AWS",
                        "Name": "AWSManagedRulesCommonRuleSet"
                    }
                },
                "OverrideAction": {
                    "None": {}
                },
                "VisibilityConfig": {
                    "SampledRequestsEnabled": true,
                    "CloudWatchMetricsEnabled": true,
                    "MetricName": "common"
                }
            }
        ],
        "VisibilityConfig": {
            "SampledRequestsEnabled": true,
            "CloudWatchMetricsEnabled": true,
            "MetricName": "lochearn-cf-waf"
        },
        "Capacity": 700,
        "ManagedByFirewallManager": false,
        "LabelNamespace": "awswaf:853169228749:webacl:lochearn-cf-waf01:",
        "RetrofittedByFirewallManager": false,
        "OnSourceDDoSProtectionConfig": {
            "ALBLowReputationMode": "ACTIVE_UNDER_DDOS"
        }
    },
    "LockToken": "ada09d16-0d63-4e7f-afc3-d079eebbc08e"
}


```

**Expected (PASS):**

- Command returns the WebACL JSON (no errors)
    
- Output includes the WebACL ARN for `lochearn-cf-waf01


## 3) keyesopendoors.com points to CloudFront

> Note: `dig` not installed on this machine. Used `nslookup` instead.

```
nslookup -type=A keyesopendoors.com
nslookup -type=A app.keyesopendoors.com
```

**Result (PASS):**

- `keyesopendoors.com` → `18.238.4.126, 18.238.4.52, 18.238.4.115, 18.238.4.99`
    
- `app.keyesopendoors.com` → `18.238.4.52, 18.238.4.115, 18.238.4.99, 18.238.4.126`




