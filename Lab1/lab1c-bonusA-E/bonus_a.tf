############################################
# Bonus A - Data + Locals
############################################

data "aws_caller_identity" "lochearn_self01" {}

data "aws_region" "lochearn_region01" {}

locals {
  lochearn_prefix = var.project_name

  # TODO: Lock this down after apply using real secret ARN
  lochearn_secret_arn_guess = aws_secretsmanager_secret.lochearn_db_secret01.arn

}
# ############################################
# # Move EC2 into PRIVATE subnet (no public IP)
# ############################################

resource "aws_instance" "lochearn_ec201_private_bonus" {
  ami                    = var.ec2_ami_id
  instance_type          = var.ec2_instance_type
  subnet_id              = aws_subnet.lochearn_private_subnets[0].id
  vpc_security_group_ids = [aws_security_group.lochearn_ec2_sg01.id]
  iam_instance_profile   = aws_iam_instance_profile.lochearn_instance_profile01.name

  user_data_replace_on_change = true

  user_data = <<-EOT
#!/bin/bash
set -euo pipefail

yum update -y
yum install -y python3 python3-pip jq mysql

mkdir -p /opt/labapp
mkdir -p /var/log/labapp
chmod 755 /var/log/labapp

cat > /opt/labapp/app.py <<'PY'
import json
import os
from datetime import datetime

import boto3
import pymysql
from flask import Flask, request

REGION = os.environ.get("AWS_REGION", "us-east-1")
SECRET_ID = os.environ.get("SECRET_ID", "lab/rds/mysql")
LOG_FILE = "/var/log/labapp/app.log"

METRIC_NAMESPACE = os.environ.get("METRIC_NAMESPACE", "Lab/lochearn")
METRIC_NAME = os.environ.get("METRIC_NAME", "DBConnectionErrors")

app = Flask(__name__)

def log(msg):
    ts = datetime.utcnow().isoformat()
    with open(LOG_FILE, "a") as f:
        f.write(f"{ts}Z {msg}\n")

def get_secret():
    client = boto3.client("secretsmanager", region_name=REGION)
    resp = client.get_secret_value(SecretId=SECRET_ID)
    return json.loads(resp["SecretString"])

def put_metric():
    cw = boto3.client("cloudwatch", region_name=REGION)
    cw.put_metric_data(
        Namespace=METRIC_NAMESPACE,
        MetricData=[{"MetricName": METRIC_NAME, "Value": 1, "Unit": "Count"}],
    )

def get_conn():
    s = get_secret()
    return pymysql.connect(
        host=s["host"],
        user=s["username"],
        password=s["password"],
        database=s["dbname"],
        port=int(s["port"]),
        connect_timeout=5,
        autocommit=True,
    )

@app.get("/health")
def health():
    try:
        with get_conn() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT 1")
        log("HEALTH OK db_connect=success")
        return "OK\n", 200, {"Content-Type": "text/plain; charset=utf-8"}
    except Exception as e:
        log(f"HEALTH ERROR db_connect=fail err={e!r}")
        try:
            put_metric()
        except Exception:
            pass
        return "DB FAIL\n", 500, {"Content-Type": "text/plain; charset=utf-8"}

@app.get("/")
def home():
    return "OK\n", 200, {"Content-Type": "text/plain; charset=utf-8"}

if __name__ == "__main__":
    log("START app_boot=1")
    app.run(host="0.0.0.0", port=80)
PY

pip3 install --no-cache-dir flask pymysql boto3 cryptography

cat > /etc/systemd/system/labapp.service <<'UNIT'
[Unit]
Description=EC2 RDS Integration Lab App (Flask)
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
Environment=AWS_REGION=us-east-1
Environment=SECRET_ID=lab/rds/mysql
Environment=METRIC_NAMESPACE=Lab/lochearn
Environment=METRIC_NAME=DBConnectionErrors
ExecStart=/usr/bin/python3 /opt/labapp/app.py
Restart=always
RestartSec=2

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable --now labapp
EOT

  tags = {
    Name = "${local.lochearn_prefix}-ec201-private"
  }
}



# ############################################
# # Security Group for VPC Interface Endpoints
# ############################################

resource "aws_security_group" "lochearn_vpce_sg01" {
  name        = "${local.lochearn_prefix}-vpce-sg01"
  description = "SG for VPC Interface Endpoints"
  vpc_id      = aws_vpc.lochearn_vpc01.id

  # TODO: Students must allow inbound 443 FROM the EC2 SG (or VPC CIDR) to endpoints.
  # NOTE: Interface endpoints ENIs receive traffic on 443.

  tags = {
    Name = "${local.lochearn_prefix}-vpce-sg01"
  }
}
resource "aws_security_group_rule" "lochearn_vpce_sg_ingress_https_from_ec2" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.lochearn_vpce_sg01.id
  source_security_group_id = aws_security_group.lochearn_ec2_sg01.id
}

# ############################################
# # VPC Endpoint - S3 (Gateway)
# ############################################

# # Explanation: S3 is the supply depot—without this, your private world starves (updates, artifacts, logs).
resource "aws_vpc_endpoint" "lochearn_vpce_s3_gw01" {
  vpc_id            = aws_vpc.lochearn_vpc01.id
  service_name      = "com.amazonaws.${data.aws_region.lochearn_region01.id}.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = [
    aws_route_table.lochearn_private_rt01.id
  ]

  tags = {
    Name = "${local.lochearn_prefix}-vpce-s3-gw01"
  }
}
# ############################################
# # VPC Endpoints - SSM (Interface)
# ############################################

# # Explanation: SSM is your Force choke—remote control without SSH, and nobody sees your keys.
resource "aws_vpc_endpoint" "lochearn_vpce_ssm01" {
  vpc_id              = aws_vpc.lochearn_vpc01.id
  service_name        = "com.amazonaws.${data.aws_region.lochearn_region01.id}.ssm"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = aws_subnet.lochearn_private_subnets[*].id
  security_group_ids = [aws_security_group.lochearn_vpce_sg01.id]

  tags = {
    Name = "${local.lochearn_prefix}-vpce-ssm01"
  }
}

# # Explanation: ec2messages is the Wookiee messenger—SSM sessions won’t work without it.
resource "aws_vpc_endpoint" "lochearn_vpce_ec2messages01" {
  vpc_id              = aws_vpc.lochearn_vpc01.id
  service_name        = "com.amazonaws.${data.aws_region.lochearn_region01.id}.ec2messages"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = aws_subnet.lochearn_private_subnets[*].id
  security_group_ids = [aws_security_group.lochearn_vpce_sg01.id]

  tags = {
    Name = "${local.lochearn_prefix}-vpce-ec2messages01"
  }
}
# # Explanation: ssmmessages is the holonet channel—Session Manager needs it to talk back.
resource "aws_vpc_endpoint" "lochearn_vpce_ssmmessages01" {
  vpc_id              = aws_vpc.lochearn_vpc01.id
  service_name        = "com.amazonaws.${data.aws_region.lochearn_region01.id}.ssmmessages"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = aws_subnet.lochearn_private_subnets[*].id
  security_group_ids = [aws_security_group.lochearn_vpce_sg01.id]

  tags = {
    Name = "${local.lochearn_prefix}-vpce-ssmmessages01"
  }
}

# ############################################
# # VPC Endpoint - CloudWatch Logs (Interface)
# ############################################

# # Explanation: CloudWatch Logs is the ship’s black box—lochearn wants crash data, always.
resource "aws_vpc_endpoint" "lochearn_vpce_logs01" {
  vpc_id              = aws_vpc.lochearn_vpc01.id
  service_name        = "com.amazonaws.${data.aws_region.lochearn_region01.id}.logs"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = aws_subnet.lochearn_private_subnets[*].id
  security_group_ids = [aws_security_group.lochearn_vpce_sg01.id]

  tags = {
    Name = "${local.lochearn_prefix}-vpce-logs01"
  }
}

# ############################################
# # VPC Endpoint - Secrets Manager (Interface)
# ############################################

# # Explanation: Secrets Manager is the locked vault—lochearn doesn’t put passwords on sticky notes.
resource "aws_vpc_endpoint" "lochearn_vpce_secrets01" {
  vpc_id              = aws_vpc.lochearn_vpc01.id
  service_name        = "com.amazonaws.${data.aws_region.lochearn_region01.id}.secretsmanager"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = aws_subnet.lochearn_private_subnets[*].id
  security_group_ids = [aws_security_group.lochearn_vpce_sg01.id]

  tags = {
    Name = "${local.lochearn_prefix}-vpce-secrets01"
  }
}

# ############################################
# # Optional: VPC Endpoint - KMS (Interface)
# ############################################

resource "aws_vpc_endpoint" "lochearn_vpce_kms01" {
  vpc_id              = aws_vpc.lochearn_vpc01.id
  service_name        = "com.amazonaws.${data.aws_region.lochearn_region01.id}.kms"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = aws_subnet.lochearn_private_subnets[*].id
  security_group_ids = [aws_security_group.lochearn_vpce_sg01.id]

  tags = {
    Name = "${local.lochearn_prefix}-vpce-kms01"
  }
}

############################################
# CloudWatch Log Group (Bonus A)
############################################

# resource "aws_cloudwatch_log_group" "lochearn_log_group01" {
#   name              = "/lab/${local.lochearn_prefix}/app"
#   retention_in_days = 7
# }


# ############################################
# # Least-Privilege IAM (BONUS A)
# ############################################

# # Explanation: lochearn doesn’t hand out the Falcon keys—this policy scopes reads to your lab paths only.
resource "aws_iam_policy" "lochearn_leastpriv_read_params01" {
  name        = "${local.lochearn_prefix}-lp-ssm-read01"
  description = "Least-privilege read for SSM Parameter Store under /lab/db/*"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadLabDbParams"
        Effect = "Allow"
        Action = [
          "ssm:GetParameter",
          "ssm:GetParameters",
          "ssm:GetParametersByPath"
        ]
        Resource = [
          "arn:aws:ssm:${data.aws_region.lochearn_region01.id}:${data.aws_caller_identity.lochearn_self01.account_id}:parameter/lab/db/*"
        ]
      }
    ]
  })
}

# # Explanation: lochearn only opens *this* vault—GetSecretValue for only your secret (not the whole planet).
resource "aws_iam_policy" "lochearn_leastpriv_read_secret01" {
  name        = "${local.lochearn_prefix}-lp-secrets-read01"
  description = "Least-privilege read for the lab DB secret"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadOnlyLabSecret"
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = local.lochearn_secret_arn_guess
      }
    ]
  })
}

# # Explanation: When the Falcon logs scream, this lets lochearn ship logs to CloudWatch without giving away the Death Star plans.
resource "aws_iam_policy" "lochearn_leastpriv_cwlogs01" {
  name        = "${local.lochearn_prefix}-lp-cwlogs01"
  description = "Least-privilege CloudWatch Logs write for the app log group"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "WriteLogs"
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = [
          "${aws_cloudwatch_log_group.lochearn_app_lg01.arn}:*"
        ]
      }

    ]
  })
}

# # Explanation: Attach the scoped policies—lochearn loves power, but only the safe kind.
resource "aws_iam_role_policy_attachment" "lochearn_attach_lp_params01" {
  role       = aws_iam_role.lochearn_ec2_role01.name
  policy_arn = aws_iam_policy.lochearn_leastpriv_read_params01.arn
}

resource "aws_iam_role_policy_attachment" "lochearn_attach_lp_secret01" {
  role       = aws_iam_role.lochearn_ec2_role01.name
  policy_arn = aws_iam_policy.lochearn_leastpriv_read_secret01.arn
}

resource "aws_iam_role_policy_attachment" "lochearn_attach_lp_cwlogs01" {
  role       = aws_iam_role.lochearn_ec2_role01.name
  policy_arn = aws_iam_policy.lochearn_leastpriv_cwlogs01.arn
}