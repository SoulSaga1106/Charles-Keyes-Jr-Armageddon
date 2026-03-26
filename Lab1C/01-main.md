############################################
# Locals (naming convention: lochearn-*)
############################################
locals {
  name_prefix = var.project_name

  ports_http  = 80
  ports_ssh   = 22
  ports_https = 443
  db_port     = 3306

  tcp_protocol   = "tcp"
  udp_protocol   = "udp"
  all_ip_address = "0.0.0.0/0"

  # For AWS SG rules, "all protocols" is represented by ip_protocol = "-1".
  # When ip_protocol = "-1", AWS expects from_port/to_port to be 0.
  all_ports    = 0
  all_protocol = "-1"

  # App / Observability
  cw_log_group_name   = "/lab/${var.project_name}/app"
  cw_metric_namespace = "Lab/${var.project_name}"
  cw_metric_name      = "DBConnectionErrors"

  # VPC Endpoints (optional bonus)
  interface_endpoint_services = toset([
    "ssm",
    "ec2messages",
    "ssmmessages",
    "logs",
    "secretsmanager",
    "kms"
  ])
}

############################################
# VPC + Internet Gateway
############################################

resource "aws_vpc" "lochearn_vpc01" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "${local.name_prefix}-vpc01" }
}

resource "aws_internet_gateway" "lochearn_igw01" {
  vpc_id = aws_vpc.lochearn_vpc01.id
  tags   = { Name = "${local.name_prefix}-igw01" }
}

############################################
# Subnets
############################################

resource "aws_subnet" "lochearn_public_subnets" {
  count                   = length(var.public_subnet_cidrs)
  vpc_id                  = aws_vpc.lochearn_vpc01.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.azs[count.index]
  map_public_ip_on_launch = true

  tags = { Name = "${local.name_prefix}-public-${count.index + 1}" }
}

resource "aws_subnet" "lochearn_private_subnets" {
  count             = length(var.private_subnet_cidrs)
  vpc_id            = aws_vpc.lochearn_vpc01.id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = var.azs[count.index]

  tags = { Name = "${local.name_prefix}-private-${count.index + 1}" }
}

############################################
# Routing
############################################

# Public RT -> IGW
resource "aws_route_table" "lochearn_public_rt01" {
  vpc_id = aws_vpc.lochearn_vpc01.id
  tags   = { Name = "${local.name_prefix}-public-rt01" }
}

resource "aws_route" "lochearn_public_default_route" {
  route_table_id         = aws_route_table.lochearn_public_rt01.id
  destination_cidr_block = local.all_ip_address
  gateway_id             = aws_internet_gateway.lochearn_igw01.id
}

resource "aws_route_table_association" "lochearn_public_rta" {
  count          = length(aws_subnet.lochearn_public_subnets)
  subnet_id      = aws_subnet.lochearn_public_subnets[count.index].id
  route_table_id = aws_route_table.lochearn_public_rt01.id
}

# Private RT -> NAT
resource "aws_route_table" "lochearn_private_rt01" {
  vpc_id = aws_vpc.lochearn_vpc01.id
  tags   = { Name = "${local.name_prefix}-private-rt01" }
}

resource "aws_route_table_association" "lochearn_private_rta" {
  count          = length(aws_subnet.lochearn_private_subnets)
  subnet_id      = aws_subnet.lochearn_private_subnets[count.index].id
  route_table_id = aws_route_table.lochearn_private_rt01.id
}

############################################
# NAT Gateway
############################################

resource "aws_eip" "lochearn_nat_eip01" {
  domain = "vpc"
  tags   = { Name = "${local.name_prefix}-nat-eip01" }
}

resource "aws_nat_gateway" "lochearn_nat01" {
  allocation_id = aws_eip.lochearn_nat_eip01.id
  subnet_id     = aws_subnet.lochearn_public_subnets[0].id

  tags       = { Name = "${local.name_prefix}-nat01" }
  depends_on = [aws_internet_gateway.lochearn_igw01]
}

resource "aws_route" "lochearn_private_default_route" {
  route_table_id         = aws_route_table.lochearn_private_rt01.id
  destination_cidr_block = local.all_ip_address
  nat_gateway_id         = aws_nat_gateway.lochearn_nat01.id
}

############################################
# Security Groups (EC2 + RDS)
############################################

# EC2 SG: HTTP from anywhere (or lock down later), egress all
resource "aws_security_group" "lochearn_ec2_sg01" {
  name        = "${local.name_prefix}-ec2-sg01"
  description = "EC2 app security group"
  vpc_id      = aws_vpc.lochearn_vpc01.id

  ingress {
    description = "HTTP"
    from_port   = local.ports_http
    to_port     = local.ports_http
    protocol    = local.tcp_protocol
    cidr_blocks = [local.all_ip_address]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [local.all_ip_address]
  }

  tags = { Name = "${local.name_prefix}-ec2-sg01" }
}


# RDS SG: inbound MySQL ONLY from EC2 SG
resource "aws_security_group" "lochearn_rds_sg01" {
  name        = "${local.name_prefix}-rds-sg01"
  description = "RDS security group (MySQL from EC2 only)"
  vpc_id      = aws_vpc.lochearn_vpc01.id

  ingress {
    description     = "MySQL from EC2 SG"
    from_port       = local.db_port
    to_port         = local.db_port
    protocol        = local.tcp_protocol
    security_groups = [aws_security_group.lochearn_ec2_sg01.id]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [local.all_ip_address]
  }

  tags = { Name = "${local.name_prefix}-rds-sg01" }
}

############################################
# RDS Subnet Group + RDS Instance (Private)
############################################

resource "aws_db_subnet_group" "lochearn_rds_subnet_group01" {
  name       = "${local.name_prefix}-rds-subnet-group01"
  subnet_ids = aws_subnet.lochearn_private_subnets[*].id

  tags = { Name = "${local.name_prefix}-rds-subnet-group01" }
}

resource "aws_db_instance" "lochearn_rds01" {
  identifier      = "${local.name_prefix}-mysql"
  engine          = var.db_engine
  instance_class  = var.db_instance_class
  storage_type    = var.storage_type
  allocated_storage       = 20
  backup_retention_period = 0

  db_name   = var.db_name
  username  = var.db_username
  password  = var.db_password

  db_subnet_group_name   = aws_db_subnet_group.lochearn_rds_subnet_group01.name
  vpc_security_group_ids = [aws_security_group.lochearn_rds_sg01.id]

  publicly_accessible = false
  skip_final_snapshot = true

  tags = { Name = "${local.name_prefix}-rds01" }
}

############################################
# Parameter Store values (/lab/db/*)
############################################

resource "aws_ssm_parameter" "lochearn_db_host" {
  name  = "/lab/db/host"
  type  = "String"
  value = aws_db_instance.lochearn_rds01.address
  overwrite = true
}

resource "aws_ssm_parameter" "lochearn_db_port" {
  name  = "/lab/db/port"
  type  = "String"
  value = tostring(aws_db_instance.lochearn_rds01.port)
  overwrite = true
}

resource "aws_ssm_parameter" "lochearn_db_name" {
  name  = "/lab/db/name"
  type  = "String"
  value = var.db_name
  overwrite = true
}

resource "aws_ssm_parameter" "lochearn_db_user" {
  name  = "/lab/db/username"
  type  = "String"
  value = var.db_username
  overwrite = true
}

############################################
# Secrets Manager secret (db creds)
############################################

resource "aws_secretsmanager_secret" "lochearn_db_secret01" {
  name                    = "lab/rds/mysql"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "lochearn_db_secret_version01" {
  secret_id = aws_secretsmanager_secret.lochearn_db_secret01.id

  secret_string = jsonencode({
    username = var.db_username
    password = var.db_password
    host     = aws_db_instance.lochearn_rds01.address
    port     = aws_db_instance.lochearn_rds01.port
    dbname   = var.db_name
  })
}

############################################
# CloudWatch Log Group (app logs)
############################################

resource "aws_cloudwatch_log_group" "lochearn_app_lg01" {
  name              = local.cw_log_group_name
  retention_in_days = 0
}

############################################
# SNS topic + subscription (incident alerts)
############################################

resource "aws_sns_topic" "lochearn_incident_topic01" {
  name = "${local.name_prefix}-incident-topic01"
}

resource "aws_sns_topic_subscription" "lochearn_incident_email01" {
  topic_arn = aws_sns_topic.lochearn_incident_topic01.arn
  protocol  = "email"
  endpoint  = var.sns_email_endpoint
}

############################################
# CloudWatch Alarm (DBConnectionErrors >= 3 per 5 min)
############################################
# This assumes your app publishes a custom metric:
# Namespace: Lab/<project>
# Metric: DBConnectionErrors
# Unit: Count
# Value increments by 1 per failed DB connect attempt
resource "aws_cloudwatch_metric_alarm" "lochearn_db_conn_errors_alarm01" {
  alarm_name          = "${local.name_prefix}-db-conn-errors"
  alarm_description   = "Alarm when DB connection errors are >= 3 in 5 minutes"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  period              = 300
  statistic           = "Sum"
  threshold           = 3
  treat_missing_data  = "notBreaching"

  namespace   = local.cw_metric_namespace
  metric_name = local.cw_metric_name

  alarm_actions = [aws_sns_topic.lochearn_incident_topic01.arn]
}

############################################
# IAM Role + Instance Profile for EC2
############################################

resource "aws_iam_role" "lochearn_ec2_role01" {
  name = "${local.name_prefix}-ec2-role01"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

# SSM core
resource "aws_iam_role_policy_attachment" "lochearn_ec2_ssm_attach" {
  role       = aws_iam_role.lochearn_ec2_role01.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Allow EC2 to read just this secret (least privilege)
resource "aws_iam_policy" "lochearn_secrets_read_policy01" {
  name        = "${local.name_prefix}-secrets-read-policy01"
  description = "Read access to the lab db secret only"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "secretsmanager:GetSecretValue",
        "secretsmanager:DescribeSecret"
      ]
      Resource = aws_secretsmanager_secret.lochearn_db_secret01.arn
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lochearn_ec2_secrets_attach" {
  role       = aws_iam_role.lochearn_ec2_role01.name
  policy_arn = aws_iam_policy.lochearn_secrets_read_policy01.arn
}

# Allow EC2 to put custom metrics + log events (for observability)
resource "aws_iam_policy" "lochearn_observability_policy01" {
  name        = "${local.name_prefix}-observability-policy01"
  description = "Allow CW Logs writes + PutMetricData"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricData"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "cloudwatch:namespace" = local.cw_metric_namespace
          }
        }
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "${aws_cloudwatch_log_group.lochearn_app_lg01.arn}:*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lochearn_ec2_observability_attach" {
  role       = aws_iam_role.lochearn_ec2_role01.name
  policy_arn = aws_iam_policy.lochearn_observability_policy01.arn
}

resource "aws_iam_instance_profile" "lochearn_instance_profile01" {
  name = "${local.name_prefix}-instance-profile01"
  role = aws_iam_role.lochearn_ec2_role01.name
}

############################################
# EC2 Instance (App Host)
############################################
# Student Deliverable: user_data must:
# - install app deps
# - read secret and connect to RDS
# - ship logs to CW log group
# - publish custom metric DBConnectionErrors when DB connect fails
resource "aws_instance" "lochearn_ec2_01" {
  ami                         = var.ec2_ami_id
  instance_type               = var.ec2_instance_type
  subnet_id                   = aws_subnet.lochearn_public_subnets[0].id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.lochearn_ec2_sg01.id]
  iam_instance_profile        = aws_iam_instance_profile.lochearn_instance_profile01.name
  user_data_replace_on_change = true

  # student supplies
  user_data = file("${path.module}/1c_user_data.sh")

  tags = { Name = "${local.name_prefix}-ec2-01" }

  depends_on = [
    aws_db_instance.lochearn_rds01,
    aws_cloudwatch_log_group.lochearn_app_lg01,
    aws_sns_topic_subscription.lochearn_incident_email01
  ]
}