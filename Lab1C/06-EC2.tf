############################################
# EC2 Instance (App Host)
############################################
resource "aws_instance" "lochearn_ec2_01" {
  ami                         = var.ec2_ami_id
  instance_type               = var.ec2_instance_type
  subnet_id                   = aws_subnet.lochearn_public_subnets[0].id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.lochearn_ec2_sg01.id]
  iam_instance_profile        = aws_iam_instance_profile.lochearn_instance_profile01.name
  user_data_replace_on_change = true

  user_data = file("${path.module}/lab2b_user_data.sh")

  tags = { Name = "${local.name_prefix}-ec2-01" }

  depends_on = [
    aws_db_instance.lochearn_rds01,
    aws_cloudwatch_log_group.lochearn_app_lg01
  ]
}