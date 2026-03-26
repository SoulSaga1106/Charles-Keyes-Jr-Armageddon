############################################
#RDS Instance (Private)
############################################

resource "aws_db_instance" "lochearn_rds01" {
  identifier              = "${local.name_prefix}-mysql"
  engine                  = var.db_engine
  instance_class          = var.db_instance_class
  storage_type            = var.storage_type
  allocated_storage       = 20
  backup_retention_period = 0

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  db_subnet_group_name   = aws_db_subnet_group.lochearn_rds_subnet_group01.name
  vpc_security_group_ids = [aws_security_group.lochearn_rds_sg01.id]

  publicly_accessible = false
  skip_final_snapshot = true

  tags = { Name = "${local.name_prefix}-rds01" }
}