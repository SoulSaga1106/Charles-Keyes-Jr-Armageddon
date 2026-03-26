

## 1. EC2 Instance Is Private

Command

```
aws ec2 describe-instances \
--instance-ids i-0217b64de74184cba \
--query "Reservations[].Instances[].PublicIpAddress"
```

Result

```
null
```

Verification

The EC2 instance has **no public IP address**, confirming it is deployed in a **private subnet**.


## 2. VPC Endpoints

Command

```
aws ec2 describe-vpc-endpoints \
--filters "Name=vpc-id,Values=vpc-01a895025f80d4908" \
--query "VpcEndpoints[].ServiceName"
```

Result

```
com.amazonaws.us-east-1.ssm
com.amazonaws.us-east-1.ec2messages
com.amazonaws.us-east-1.ssmmessages
com.amazonaws.us-east-1.logs
com.amazonaws.us-east-1.secretsmanager
com.amazonaws.us-east-1.s3
```

Verification

The VPC contains interface endpoints for AWS services including SSM, CloudWatch Logs, Secrets Manager, and S3.  
This allows private EC2 instances to communicate with AWS services **without requiring internet or NAT gateway access**.


## 3. Session Manager Works (No SSH)

Command

```bash
aws ssm describe-instance-information \
  --query "InstanceInformationList[].InstanceId"
```

Result

```
i-0217b64de74184cba
```

Verification

At least one private instance ID appears in the SSM managed instance list, confirming **Session Manager connectivity works without SSH**.


## 4. Instance Can Read Configuration Stores

This test verifies that the private EC2 instance can retrieve configuration data from both **AWS Systems Manager Parameter Store** and **AWS Secrets Manager** using its IAM role and VPC endpoints.

The commands were executed from inside the EC2 instance via **SSM Session Manager**.

---

### Parameter Store Access

Command

```
aws ssm get-parameter \
--name /lab/db/endpoint \
--region us-east-1
```

Result

```
{
    "Parameter": {
        "Name": "/lab/db/endpoint",
        "Value": "lab-mysql.cedokysgcrdu.us-east-1.rds.amazonaws.com"
    }
}
```

Verification

The EC2 instance successfully retrieved the database endpoint from **AWS Systems Manager Parameter Store**, confirming that:

- IAM permissions allow parameter retrieval
- The SSM VPC endpoint is functioning
- Private instances can access configuration data without internet access

---

### Secrets Manager Access

Command

```
aws secretsmanager get-secret-value \
--secret-id lab/rds/mysql \
--region us-east-1
```

Result

```
{
  "dbname": "labdb",
  "host": "lochearn-mysql.cedokysgcrdu.us-east-1.rds.amazonaws.com",
  "port": 3306,
  "username": "admin"
}
```

Verification

The EC2 instance successfully retrieved database credentials from **AWS Secrets Manager**, confirming that:

- IAM permissions allow `GetSecretValue`
- The Secrets Manager VPC endpoint is operational
- Private instances can securely retrieve secrets without internet access

## 5. CloudWatch Logs Delivery Path

### Confirm log group exists

Command

```bash
MSYS_NO_PATHCONV=1 aws logs describe-log-groups \
  --region us-east-1 \
  --log-group-name-prefix "/aws/ec2/" \
  --query "logGroups[].logGroupName" \
  --output table
```

Result

```
/aws/ec2/lab-rds-app
```

Verification

The CloudWatch Logs group for the EC2 application exists, confirming that the application logging configuration is active.

---

### Confirm log streams exist (log delivery working)

Command

```bash
MSYS_NO_PATHCONV=1 aws logs describe-log-streams \
  --log-group-name /aws/ec2/lab-rds-app \
  --region us-east-1 \
  --order-by LastEventTime \
  --descending \
  --max-items 5
```

Result

```json
{
    "logStreams": [
        {
            "logStreamName": "i-0d6aaaa4118db46f3-rdsapp",
            "creationTime": 1771779479263,
            "firstEventTimestamp": 1771779474162,
            "lastEventTimestamp": 1771787782162,
            "lastIngestionTime": 1771787783162
        }
    ]
}
```

Verification

The presence of log streams in `/aws/ec2/lab-rds-app` confirms that the EC2 instance is successfully delivering application logs to **CloudWatch Logs**. This demonstrates that the logging path is functional and the application can publish logs to AWS logging services.