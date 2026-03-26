output "db_instance_id" {
  value = aws_db_instance.lochearn_rds01.id
}

output "db_endpoint" {
  value = aws_db_instance.lochearn_rds01.address
}

output "db_port" {
  value = aws_db_instance.lochearn_rds01.port
}

output "db_name" {
  value = aws_db_instance.lochearn_rds01.db_name
}