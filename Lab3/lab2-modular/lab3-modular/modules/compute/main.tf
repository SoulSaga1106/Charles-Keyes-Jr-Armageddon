############################################
# Latest Amazon Linux 2023 AMI
############################################
data "aws_ami" "lochearn_al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-6.1-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

############################################
# IAM Role for SSM
############################################
resource "aws_iam_role" "lochearn_ec2_role01" {
  name = "${var.name_prefix}-ec2-role01"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "${var.name_prefix}-ec2-role01"
  }
}

resource "aws_iam_role_policy_attachment" "lochearn_ssm_core" {
  role       = aws_iam_role.lochearn_ec2_role01.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "lochearn_ec2_profile01" {
  name = "${var.name_prefix}-ec2-profile01"
  role = aws_iam_role.lochearn_ec2_role01.name
}

############################################
# EC2 App Instance
############################################
resource "aws_instance" "lochearn_app01" {
  ami                    = data.aws_ami.lochearn_al2023.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.ec2_sg_id]
  iam_instance_profile   = aws_iam_instance_profile.lochearn_ec2_profile01.name

  associate_public_ip_address = false

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  user_data = <<-EOF
              #!/bin/bash
              dnf update -y
              dnf install -y nginx
              systemctl enable nginx
              systemctl start nginx

              cat > /usr/share/nginx/html/index.html <<HTML
              <!DOCTYPE html>
              <html>
              <head>
                <title>${var.name_prefix} app</title>
              </head>
              <body>
                <h1>${var.name_prefix} app is running</h1>
                <p>Served from EC2 in a private subnet.</p>
                <p>App port: ${var.app_port}</p>
              </body>
              </html>
              HTML
              EOF

  tags = {
    Name = "${var.name_prefix}-ec2-app01"
  }
}

terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}