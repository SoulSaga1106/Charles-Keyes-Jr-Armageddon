output "lochearn_vpc_id" {
  value = aws_vpc.lochearn_vpc01.id
}

output "lochearn_public_subnet_ids" {
  value = aws_subnet.lochearn_public_subnets[*].id
}

output "lochearn_private_subnet_ids" {
  value = aws_subnet.lochearn_private_subnets[*].id
}

output "lab_ec2_public_ip" {
  value = aws_instance.lochearn_ec2_01.public_ip
}

output "lab_ec2_public_dns" {
  value = aws_instance.lochearn_ec2_01.public_dns
}

output "lab_rds_endpoint" {
  value = aws_db_instance.lochearn_rds01.address
}

output "lab_secret_name" {
  value = aws_secretsmanager_secret.lochearn_db_secret01.name
}

output "lab_secret_arn" {
  value = aws_secretsmanager_secret.lochearn_db_secret01.arn
}





##############################################################################
#BONUS A OUTPUTS
############################################################################


output "lochearn_vpce_ssm_id" {
  value = aws_vpc_endpoint.lochearn_vpce_ssm01.id
}

output "lochearn_vpce_logs_id" {
  value = aws_vpc_endpoint.lochearn_vpce_logs01.id
}

output "lochearn_vpce_secrets_id" {
  value = aws_vpc_endpoint.lochearn_vpce_secrets01.id
}

output "lochearn_vpce_s3_id" {
  value = aws_vpc_endpoint.lochearn_vpce_s3_gw01.id
}

output "lochearn_private_ec2_instance_id_bonus" {
  value = aws_instance.lochearn_ec201_private_bonus.id
}

output "lochearn_private_ec2_public_ip_bonus" {
  value = aws_instance.lochearn_ec201_private_bonus.public_ip
}


##########################################################################
#Bonus B OUTPUTS
##########################################################################

# Explanation: Outputs are the mission coordinates — where to point your browser and your blasters.
output "lochearn_alb_dns_name" {
  value = aws_lb.lochearn_alb01.dns_name
}

output "lochearn_app_fqdn" {
  value = "${var.app_subdomain}.${var.domain_name}"
}

output "lochearn_target_group_arn" {
  value = aws_lb_target_group.lochearn_tg01.arn
}

output "lochearn_alb_arn" {
  value = aws_lb.lochearn_alb01.arn
}

#####################################################################################
#BONUS D OUTPUTS
####################################################################################

# Explanation: Apex URL is the front gate — humans type this when they forget subdomains.
output "lochearn_apex_url_https" {
  value = "https://${var.domain_name}"
}

# Explanation: Log bucket name is where the footprints live — useful when hunting 5xx or WAF blocks.
output "lochearn_alb_logs_bucket_name" {
  value = var.enable_alb_access_logs ? aws_s3_bucket.lochearn_alb_logs_bucket01[0].bucket : null
}


