
## 1) ALB exists and is active

Command

```bash
aws elbv2 describe-load-balancers \
  --region us-east-1 \
  --names lochearn-alb01 \
  --query "LoadBalancers[0].State.Code" \
  --output text
```

Expected

```text
active
```

Verification

The Application Load Balancer exists and is in the `active` state.


## 2) HTTPS listener exists on port 443

Command 

```bash
aws elbv2 describe-listeners \
  --region us-east-1 \
  --load-balancer-arn arn:aws:elasticloadbalancing:us-east-1:853169228749:loadbalancer/app/lochearn-alb01/779a25431dac56a6 \
  --query "Listeners[].Port" \
  --output table
```

Expected

- Output includes:

```text
443
```

Verification

The ALB has a listener on port 443, confirming HTTPS is configured.


## 3) Target is healthy

### Step A 

```bash
aws elbv2 describe-target-groups \
  --region us-east-1 \
  --names lochearn-tg01 \
  --query "TargetGroups[0].TargetGroupArn" \
  --output text
```

### Step B 

```bash
aws elbv2 describe-target-health \
  --region us-east-1 \
  --target-group-arn <TG_ARN> \
  --query "TargetHealthDescriptions[].TargetHealth.State" \
  --output table
```

Expected

```text
healthy
```

Verification

The targets behind the ALB are healthy and passing health checks.



## 4) WAF attached to the ALB

Command

```bash
aws wafv2 get-web-acl-for-resource \
  --region us-east-1 \
  --resource-arn arn:aws:elasticloadbalancing:us-east-1:853169228749:loadbalancer/app/lochearn-alb01/779a25431dac56a6
```

Expected

{
    "WebACL": {
        "Name": "lochearn-waf01",
        "Id": "dbc019ee-9cbb-4979-8ac9-e8db2616f413",
        "ARN": "arn:aws:wafv2:us-east-1:853169228749:regional/webacl/lochearn-waf01/dbc019ee-9cbb-4979-8ac9-e8db2616f413", 
        "DefaultAction": {
            "Allow": {}
        },
        "Description": "",
        "Rules": [
            {
                "Name": "AWSManagedRulesCommonRuleSet",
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
                    "MetricName": "lochearn-waf-common"
                }
            }
        ],
        "VisibilityConfig": {
            "SampledRequestsEnabled": true,
            "CloudWatchMetricsEnabled": true,
            "MetricName": "lochearn-waf01"
        },
        "Capacity": 700,
        "ManagedByFirewallManager": false,
        "LabelNamespace": "awswaf:853169228749:webacl:lochearn-waf01:",
        "RetrofittedByFirewallManager": false,
        "OnSourceDDoSProtectionConfig": {
            "ALBLowReputationMode": "ACTIVE_UNDER_DDOS"
        }
``
Verification

The Web ACL is attached to the ALB, confirming WAF protection is in place.



## 5) ALB 5xx Alarm Exists

Command

```bash
aws cloudwatch describe-alarms \
  --region us-east-1 \
  --alarm-name-prefix "lochearn-alb-5xx" \
  --query "MetricAlarms[].{Name:AlarmName,State:StateValue}" \
  --output table
```

Result

```text
Name:  lochearn-alb-5xx-alarm01
State: INSUFFICIENT_DATA
```

Verification

The CloudWatch alarm for ALB 5xx errors exists (`lochearn-alb-5xx-alarm01`).  
`INSUFFICIENT_DATA` indicates CloudWatch has not collected enough metric data yet, which is normal for a new/low-traffic ALB.


## 6) CloudWatch dashboard exists

Command

```bash
aws cloudwatch list-dashboards \
  --region us-east-1 \
  --dashboard-name-prefix "lochearn" \
  --query "DashboardEntries[].DashboardName" \
  --output table
```

Expected

```text
lochearn-dashboard01
```

Verification

A CloudWatch dashboard exists for the environment.
