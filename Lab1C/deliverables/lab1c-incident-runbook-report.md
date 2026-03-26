

## Summary

This lab simulated a production database outage by intentionally breaking EC2 → RDS connectivity using Terraform. The failure triggered CloudWatch alarms and SNS notifications. The issue was resolved by restoring the correct security group rule through Infrastructure as Code.

---

## 1. Incident Trigger

### Change Introduced

terraform apply -var="incident_mode=true"

### Infrastructure Impact

The RDS security group ingress rule was modified:

Removed:

- MySQL (3306) from EC2 security group
    

Added:

- MySQL (3306) from 127.0.0.1/32
    

Effect:  
EC2 instances could no longer connect to the RDS database.

Evidence files:

- lab1c-incident-apply-on.txt
    
- lab1c-incident-sg-on.txt
    

---

## 2. Symptoms Observed

Immediately after the change:

- /health returned HTTP 500
    
- Application logs showed DB connection failures
    
- Database-dependent endpoints failed
    

Evidence file:

- lab1c-incident-health-fail.txt
    

---

## 3. Detection

### CloudWatch Alarm Triggered

Alarm Name:

lochearn-db-connection-failure

Configuration:

- Metric: DBConnectionErrors
    
- Namespace: Lab/lochearn
    
- Threshold: >= 3 errors in 5 minutes
    
- Period: 300 seconds
    
- Evaluation Periods: 1
    

State transition observed:

OK → ALARM

### SNS Notification

Alarm action executed:

- SNS topic: lochearn-incident-topic
    
- Email notification delivered to subscribed address
    

Evidence files:

- lab1c-incident-alarm-fired.txt
    
- lab1c-incident-alarm-history.txt
    

---

## 4. Root Cause

The RDS security group no longer allowed inbound MySQL traffic (port 3306) from the EC2 security group.

Because:

- RDS is deployed in private subnets
    
- Only EC2 instances inside the VPC should access it
    

Blocking the EC2 security group broke database connectivity at the network layer.

---

## 5. Recovery Action

Executed:

terraform apply -var="incident_mode=false"

### Infrastructure Restored

Reinstated rule:

- MySQL (3306) allowed from EC2 security group
    

Removed:

- 127.0.0.1/32 rule
    

Evidence file:

- lab1c-incident-apply-off.txt
    

---

## 6. Post-Recovery Verification

### Application Health

curl http://<EC2_PUBLIC_DNS>/health

Result:

HTTP 200 OK

Evidence:

- lab1c-incident-health-recovered.txt
    

### Alarm State

State transition:

ALARM → OK

Evidence:

- lab1c-incident-alarm-recovered.txt
    

---

