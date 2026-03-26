############################################
# Security Groups for RDS
############################################
resource "aws_security_group" "lochearn_rds_sg01" {
  name        = "${local.name_prefix}-rds-sg01"
  description = "RDS security group (MySQL from EC2 only)"
  vpc_id      = aws_vpc.lochearn_vpc01.id

  # NORMAL MODE: allow MySQL from EC2 SG
  dynamic "ingress" {
    for_each = var.incident_mode ? [] : [1]
    content {
      description     = "MySQL from EC2 SG"
      from_port       = local.db_port
      to_port         = local.db_port
      protocol        = local.tcp_protocol
      security_groups = [aws_security_group.lochearn_ec2_sg01.id]
    }
  }

  # INCIDENT MODE: allow MySQL from nowhere useful (blocks EC2)
  dynamic "ingress" {
    for_each = var.incident_mode ? [1] : []
    content {
      description = "INCIDENT TEST - block EC2 (allow localhost only)"
      from_port   = local.db_port
      to_port     = local.db_port
      protocol    = local.tcp_protocol
      cidr_blocks = ["127.0.0.1/32"]
    }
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