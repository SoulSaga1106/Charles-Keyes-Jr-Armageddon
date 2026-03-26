
############################################
# RDS Subnet Group 
############################################

resource "aws_db_subnet_group" "lochearn_rds_subnet_group01" {
  name       = "${local.name_prefix}-rds-subnet-group01"
  subnet_ids = aws_subnet.lochearn_private_subnets[*].id

  tags = { Name = "${local.name_prefix}-rds-subnet-group01" }
}



