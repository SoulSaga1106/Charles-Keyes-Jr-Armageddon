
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
