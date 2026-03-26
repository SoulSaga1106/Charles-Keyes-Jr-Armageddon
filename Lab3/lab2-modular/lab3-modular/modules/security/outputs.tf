output "alb_sg_id" {
  value = aws_security_group.lochearn_alb_sg01.id
}

output "ec2_sg_id" {
  value = aws_security_group.lochearn_ec2_sg01.id
}

output "rds_sg_id" {
  value = aws_security_group.lochearn_rds_sg01.id
}