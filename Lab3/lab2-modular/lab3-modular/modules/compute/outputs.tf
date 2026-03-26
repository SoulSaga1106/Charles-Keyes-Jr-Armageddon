output "instance_id" {
  value = aws_instance.lochearn_app01.id
}

output "private_ip" {
  value = aws_instance.lochearn_app01.private_ip
}

output "instance_profile_name" {
  value = aws_iam_instance_profile.lochearn_ec2_profile01.name
}

output "iam_role_name" {
  value = aws_iam_role.lochearn_ec2_role01.name
}