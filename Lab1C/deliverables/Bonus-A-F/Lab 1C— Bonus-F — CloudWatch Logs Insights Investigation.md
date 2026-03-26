
## Overview

This section demonstrates how CloudWatch Logs Insights can be used during an incident to analyze WAF activity and application behavior.

The queries below were executed against the WAF log group:

```
aws-waf-logs-lochearn-webacl01
```

Time range used during investigation:

```
Last 15 minutes
```

---

# A) WAF Log Analysis

## A1 — Top WAF Actions (ALLOW vs BLOCK)

Query

```
fields @timestamp, action
| stats count() as hits by action
| sort hits desc
```

Example Result

| action | hits |
|------|------|
| ALLOW | 33 |
| BLOCK | 1 |

Interpretation

Most traffic was legitimate and allowed through the WAF, while a small number of requests were blocked by managed security rules.

---

## A2 — Top Client IP Addresses

Query

```
fields @timestamp, httpRequest.clientIp as clientIp
| stats count() as hits by clientIp
| sort hits desc
| limit 25
```

Example Result

| clientIp | hits |
|--------|------|
| 100.31.45.45 | 12 |
| 204.76.203.206 | 8 |
| 176.65.148.161 | 5 |

Interpretation

These IP addresses generated the most traffic during the observation window.

---

## A3 — Top Requested URIs

Query

```
fields @timestamp, httpRequest.uri as uri
| stats count() as hits by uri
| sort hits desc
| limit 25
```

Example Result

| uri | hits |
|-----|------|
| / | 16 |
| /health | 7 |
| /.env | 2 |
| /wp-login.php | 1 |
| /admin | 1 |
| /notes | 1 |
| /list | 1 |

Interpretation

Most traffic accessed the application root or health endpoint. Some requests attempted to access sensitive paths such as `.env` or `wp-login.php`, which are common automated scanning attempts.

---

## A4 — Blocked Requests

Query

```
fields @timestamp, action, httpRequest.clientIp as clientIp, httpRequest.uri as uri
| filter action = "BLOCK"
| stats count() as blocks by clientIp, uri
| sort blocks desc
| limit 25
```

Example Result

| clientIp | uri | blocks |
|--------|-----|------|
| 176.65.149.234 | / | 1 |

Interpretation

A request from a Netherlands IP address was blocked due to a missing User-Agent header.

---

## A5 — WAF Rule Responsible for Blocking

Query

```
fields @timestamp, action, terminatingRuleId, terminatingRuleType
| filter action = "BLOCK"
| stats count() as blocks by terminatingRuleId, terminatingRuleType
| sort blocks desc
| limit 25
```

Example Result

| terminatingRuleId | terminatingRuleType | blocks |
|------------------|--------------------|-------|
| AWSManagedRulesCommonRuleSet | MANAGED_RULE_GROUP | 1 |

Interpretation

The AWS managed rule set blocked the request due to the `NoUserAgent_HEADER` rule.

---

# B) Incident Investigation Workflow

During an incident investigation, engineers follow a structured analysis process.

## Step 1 — Confirm Alert Window

CloudWatch alarms are used to detect anomalies such as spikes in:

- ALB 5xx errors
- database connection failures
- unusual traffic patterns

The investigation window typically begins with the alarm trigger time.

---

## Step 2 — Determine Cause: Attack vs Backend Failure

Two quick checks are performed:

### Check WAF activity

Query A1 and A4 show whether blocked requests spike.

If WAF blocks increase rapidly, the issue may be caused by malicious or scanning traffic.

### Check application errors

Application logs are analyzed to determine if database or backend failures occurred.

If errors spike but WAF activity is normal, the issue likely originates from the backend.

---

## Step 3 — Classify the Failure

Typical indicators include:

Credential errors

```
Access denied
authentication failed
```

Network or routing issues

```
timeout
no route to host
connection refused
```

Security group or service issues

```
port refused
service unavailable
```

---

## Step 4 — Recovery Verification

Once the issue is corrected, engineers verify that the system has recovered.

Verification checks include:

Application health endpoint

```
curl https://app.keyesopendoors.com/health
```

Expected result

```
HTTP/1.1 200 OK
```

Application functionality

```
curl https://app.keyesopendoors.com/list
```

CloudWatch alarms return to state:

```
OK
```

WAF traffic stabilizes and normal requests resume.

---

# Conclusion

CloudWatch Logs Insights enables engineers to quickly investigate security events and operational incidents.

In this lab environment, Logs Insights was used to:

- identify allowed vs blocked traffic
- determine which IP addresses were generating requests
- identify suspicious scanning behavior
- verify WAF rule effectiveness
- confirm system recovery after investigation

This workflow mirrors real-world security and operations practices used by cloud engineering and DevSecOps teams.