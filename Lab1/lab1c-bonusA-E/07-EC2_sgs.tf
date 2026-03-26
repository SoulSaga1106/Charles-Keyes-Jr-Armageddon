
############################################
# Security Groups for EC2 
############################################

# EC2 SG: HTTP from anywhere (or lock down later), egress all
resource "aws_security_group" "lochearn_ec2_sg01" {
  name        = "${local.name_prefix}-ec2-sg01"
  description = "EC2 app security group"
  vpc_id      = aws_vpc.lochearn_vpc01.id

  # ingress {
  #   description = "HTTP"
  #   from_port   = local.ports_http
  #   to_port     = local.ports_http
  #   protocol    = local.tcp_protocol
  #   cidr_blocks = [local.all_ip_address]
  # }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [local.all_ip_address]
  }

  tags = { Name = "${local.name_prefix}-ec2-sg01" }
}
