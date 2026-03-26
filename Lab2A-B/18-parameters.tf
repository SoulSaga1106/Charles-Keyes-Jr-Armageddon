############################################
# Parameter Store values (/lab/db/*)
############################################

resource "aws_ssm_parameter" "lochearn_db_host" {
  name      = "/lab/db/host"
  type      = "String"
  value     = aws_db_instance.lochearn_rds01.address
  overwrite = true
}

resource "aws_ssm_parameter" "lochearn_db_port" {
  name      = "/lab/db/port"
  type      = "String"
  value     = tostring(aws_db_instance.lochearn_rds01.port)
  overwrite = true
}

resource "aws_ssm_parameter" "lochearn_db_name" {
  name      = "/lab/db/name"
  type      = "String"
  value     = var.db_name
  overwrite = true
}

resource "aws_ssm_parameter" "lochearn_db_user" {
  name      = "/lab/db/username"
  type      = "String"
  value     = var.db_username
  overwrite = true
}