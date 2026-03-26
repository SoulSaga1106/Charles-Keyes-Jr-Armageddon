
1) From your workstation (metadata checks; role attach + secret exists)

```
cekde@Keyes MINGW64 ~/documents/theowaf/projects/armageddon/keyes-jr-ec2-rds (main)
$ chmod +x gate_secrets_and_role.sh

AWS_PROFILE=personal \
REGION=us-east-1 \
INSTANCE_ID=i-0d6aaaa4118db46f3 \
SECRET_ID=lab1a/rds/mysql \
./gate_secrets_and_role.sh

=== SEIR Gate: Secrets + EC2 Role Verification ===
Timestamp (UTC): 2026-02-22T14:35:59Z
Region:          us-east-1
Instance ID:     i-0d6aaaa4118db46f3
Secret ID:       lab1a/rds/mysql
Resolved Role:   lab-ec2-secrets-role-3
Caller ARN:      arn:aws:iam::853169228749:user/Soul
-----------------------------------------------
PASS: aws sts get-caller-identity succeeded (credentials OK).
PASS: secret exists and is describable (lab1a/rds/mysql).
INFO: rotation requirement disabled (REQUIRE_ROTATION=false).
PASS: no resource policy found (OK) or not applicable (lab1a/rds/mysql).
PASS: instance has IAM instance profile attached (i-0d6aaaa4118db46f3).
PASS: resolved instance profile -> role (lab-ec2-secrets-role-3 -> lab-ec2-secrets-role-3).
INFO: EXPECTED_ROLE_NAME not set; using resolved role (lab-ec2-secrets-role-3).
INFO: on-instance checks skipped (not running as expected role on EC2).

Warnings:
  - WARN: current caller ARN is not assumed-role/lab-ec2-secrets-role-3 (you may be running off-instance).

RESULT: PASS
===============================================

Wrote: gate_result.json
```

Strict mode: require rotation enabled

```
cekde@Keyes MINGW64 ~/documents/theowaf/projects/armageddon/keyes-jr-ec2-rds (main)
$ REQUIRE_ROTATION=true \
AWS_PROFILE=personal \
REGION=us-east-1 \
INSTANCE_ID=i-0d6aaaa4118db46f3 \
SECRET_ID=lab1a/rds/mysql \
./gate_secrets_and_role.sh

=== SEIR Gate: Secrets + EC2 Role Verification ===
Timestamp (UTC): 2026-02-22T14:46:21Z
Region:          us-east-1
Instance ID:     i-0d6aaaa4118db46f3
Secret ID:       lab1a/rds/mysql
Resolved Role:   lab-ec2-secrets-role-3
Caller ARN:      arn:aws:iam::853169228749:user/Soul
-----------------------------------------------
PASS: aws sts get-caller-identity succeeded (credentials OK).
PASS: secret exists and is describable (lab1a/rds/mysql).
PASS: secret rotation enabled (lab1a/rds/mysql).
PASS: no resource policy found (OK) or not applicable (lab1a/rds/mysql).
PASS: instance has IAM instance profile attached (i-0d6aaaa4118db46f3).
PASS: resolved instance profile -> role (lab-ec2-secrets-role-3 -> lab-ec2-secrets-role-3).
INFO: EXPECTED_ROLE_NAME not set; using resolved role (lab-ec2-secrets-role-3).
INFO: on-instance checks skipped (not running as expected role on EC2).

Warnings:
  - WARN: current caller ARN is not assumed-role/lab-ec2-secrets-role-3 (you may be running off-instance).

RESULT: PASS
===============================================
Wrote: gate_result.json

```


1a) From inside the EC2 instance (prove the instance role can actually read the secret)

```
sh-5.2$ aws secretsmanager get-secret-value \
  --secret-id lab1a/rds/mysql \
  --region us-east-1 \
  --query SecretString \
  --output text >/dev/null \
&& echo "PASS: EC2 role can read secret value (lab1a/rds/mysql)" \
|| echo "FAIL: EC2 role cannot read secret value (lab1a/rds/mysql)"
PASS: EC2 role can read secret value (lab1a/rds/mysql)
```

2) Basic: verify RDS isn’t public + SG-to-SG rule exists

```
cekde@Keyes MINGW64 ~/documents/theowaf/projects/armageddon/keyes-jr-ec2-rds (main)
$ chmod +x gate_network_db.sh

AWS_PROFILE=personal \
REGION=us-east-1 \
INSTANCE_ID=i-0d6aaaa4118db46f3 \
DB_ID=lab-mysql \
./gate_network_db.sh

=== SEIR Gate: Network + RDS Verification ===
Timestamp (UTC): 2026-02-22T15:20:23Z
Region:          us-east-1
EC2 Instance:    i-0d6aaaa4118db46f3
RDS Instance:    lab-mysql
Engine:          mysql
DB Port:         3306
Caller ARN:      arn:aws:iam::853169228749:user/Soul
-------------------------------------------
PASS: aws sts get-caller-identity succeeded (credentials OK).
PASS: RDS instance exists (lab-mysql).
PASS: RDS is not publicly accessible (PubliclyAccessible=False).
PASS: discovered DB port = 3306 (engine=mysql).
PASS: EC2 security groups resolved (i-0d6aaaa4118db46f3): sg-019c3c734ab56a15f
PASS: RDS security groups resolved (lab-mysql): sg-08dc8dfa8d18185fc
PASS: RDS SG allows DB port 3306 from EC2 SG (SG-to-SG ingress present).
INFO: private subnet check disabled (CHECK_PRIVATE_SUBNETS=false).

RESULT: PASS
===========================================

Wrote: gate_result.json
```


2a) Strict: also verify DB subnets are private (no IGW route)

```
cekde@Keyes MINGW64 ~/documents/theowaf/projects/armageddon/keyes-jr-ec2-rds (main)
$ CHECK_PRIVATE_SUBNETS=true \
AWS_PROFILE=personal \
REGION=us-east-1 \
INSTANCE_ID=i-0d6aaaa4118db46f3 \
DB_ID=lab-mysql \
./gate_network_db.sh

=== SEIR Gate: Network + RDS Verification ===
Timestamp (UTC): 2026-02-22T15:23:59Z
Region:          us-east-1
EC2 Instance:    i-0d6aaaa4118db46f3
RDS Instance:    lab-mysql
Engine:          mysql
DB Port:         3306
Caller ARN:      arn:aws:iam::853169228749:user/Soul
-------------------------------------------
PASS: aws sts get-caller-identity succeeded (credentials OK).
PASS: RDS instance exists (lab-mysql).
PASS: RDS is not publicly accessible (PubliclyAccessible=False).
PASS: discovered DB port = 3306 (engine=mysql).
PASS: EC2 security groups resolved (i-0d6aaaa4118db46f3): sg-019c3c734ab56a15f
PASS: RDS security groups resolved (lab-mysql): sg-08dc8dfa8d18185fc
PASS: RDS SG allows DB port 3306 from EC2 SG (SG-to-SG ingress present).
INFO: DB subnet group (lab-private-dbsubnets) subnets: subnet-04dec3210b8b187d4 subnet-024e0b287f7c987f7
PASS: subnet subnet-04dec3210b8b187d4 shows no IGW route (private check OK).
PASS: subnet subnet-024e0b287f7c987f7 shows no IGW route (private check OK).

RESULT: PASS
===========================================

Wrote: gate_result.json
```

2b) If endpoint port discovery fails, override it

```
cekde@Keyes MINGW64 ~/documents/theowaf/projects/armageddon/keyes-jr-ec2-rds (main)
$ DB_PORT=3306 \
AWS_PROFILE=personal \
REGION=us-east-1 \
INSTANCE_ID=i-0d6aaaa4118db46f3 \
DB_ID=lab-mysql \
./gate_network_db.sh

=== SEIR Gate: Network + RDS Verification ===
Timestamp (UTC): 2026-02-22T15:32:45Z
Region:          us-east-1
EC2 Instance:    i-0d6aaaa4118db46f3
RDS Instance:    lab-mysql
Engine:          mysql
DB Port:         3306
Caller ARN:      arn:aws:iam::853169228749:user/Soul
-------------------------------------------
PASS: aws sts get-caller-identity succeeded (credentials OK).
PASS: RDS instance exists (lab-mysql).
PASS: RDS is not publicly accessible (PubliclyAccessible=False).
INFO: using DB_PORT override = 3306.
PASS: EC2 security groups resolved (i-0d6aaaa4118db46f3): sg-019c3c734ab56a15f
PASS: RDS security groups resolved (lab-mysql): sg-08dc8dfa8d18185fc
PASS: RDS SG allows DB port 3306 from EC2 SG (SG-to-SG ingress present).
INFO: private subnet check disabled (CHECK_PRIVATE_SUBNETS=false).

RESULT: PASS
===========================================

Wrote: gate_result.json

```


Final Results: 
gate_result.json 

```
{

  "gate": "network_db",

  "timestamp_utc": "2026-02-22T15:40:37Z",

  "region": "us-east-1",

  "instance_id": "i-0d6aaaa4118db46f3",

  "db_id": "lab-mysql",

  "engine": "mysql",

  "db_port": "3306",

  "publicly_accessible": "False",

  "ec2_security_groups": "sg-019c3c734ab56a15f",

  "rds_security_groups": "sg-08dc8dfa8d18185fc",

  "db_subnet_group": "lab-private-dbsubnets",

  "toggles": {

    "check_private_subnets": true

  },

  "status": "PASS",

  "exit_code": 0,

  "details": [

"PASS: aws sts get-caller-identity succeeded (credentials OK).\nPASS: RDS instance exists (lab-mysql).\nPASS: RDS is not publicly accessible (PubliclyAccessible=False).\nPASS: discovered DB port = 3306 (engine=mysql).\nPASS: EC2 security groups resolved (i-0d6aaaa4118db46f3): sg-019c3c734ab56a15f\nPASS: RDS security groups resolved (lab-mysql): sg-08dc8dfa8d18185fc\nPASS: RDS SG allows DB port 3306 from EC2 SG (SG-to-SG ingress present).\nINFO: DB subnet group (lab-private-dbsubnets) subnets: subnet-04dec3210b8b187d4  subnet-024e0b287f7c987f7\nPASS: subnet subnet-04dec3210b8b187d4 shows no IGW route (private check OK).\nPASS: subnet subnet-024e0b287f7c987f7 shows no IGW route (private check OK)."],

  "warnings": [],

  "failures": []

}
```
```

```


